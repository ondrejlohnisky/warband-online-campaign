# Jak napsat skript pro server

**Česky** · [English](../en/scripting.md)

Návod pro hostitele serveru Warband Online Campaign. Skripty v jazyce Lua přidají serveru vlastní pravidla, události,
úkoly a příkazy, aniž by hráči cokoli instalovali. Kdo zná SA-MP, najde tu obdobu Pawn: herní režim (`main.lua`) a
filterscripty (`examples`). Všechny události a funkce popisuje [lua_api.md](lua_api.md).

## 1. Zapnutí

1. Ve složce serveru (vedle `wbmp-server.exe`) je složka `scripts`. Zkopíruj `scripts\example_main.lua` jako
   `scripts\main.lua`.
2. Spusť server. Ve `wbmp.log` uvidíš `lua: scripts\main.lua loaded`.
3. Po každé změně souboru napiš ve hře v chatu `/reload` (jako admin) nebo klikni v okně F9, záložka Svět, na
   „Načíst Lua znovu". Svět se nerestartuje.

Chyba ve skriptu se objeví ve `wbmp.log` jako `lua: error in ...` s číslem řádku. Svět běží dál.

## 2. Hotové události

V `main.lua` jsou zakomentované řádky `wb.include("examples/...")`. Smaž na začátku `--` a dej `/reload`:

```lua
wb.include("examples/welcome_rules.lua")   -- uvítání a pravidla, /rules
wb.include("examples/town_tax.lua")        -- daňový den ve městě
```

Hotové skripty jdou zapnout všechny najednou, nepřekáží si.

## 3. První vlastní skript

Uvítání a příkaz, který hráči ukáže jeho peníze:

```lua
wb.on("player_connect", function(player)
  wb.chat.send(player.slot, wb.text("Welcome, " .. player.name .. "!", "Vítej, " .. player.name .. "!"))
end)

wb.command("money", {help = wb.text("your purse", "tvůj měšec")}, function(player)
  local gold = wb.player.gold(player.slot)
  wb.chat.send(player.slot, wb.text("You have ", "Máš ") .. gold .. wb.text(" denars.", " denárů."))
end)
```

- `wb.on("událost", funkce)` poslouchá událost. Seznam: [lua_api.md, kapitola 2](lua_api.md#2-události-callbacky).
  Jména ze SA-MP fungují taky: `function OnPlayerConnect(player) ... end`.
- `wb.command("jméno", volby, funkce)` přidá příkaz `/jméno`. Hráč ho uvidí v `/help`.
- `wb.text(anglicky, česky)`: každý hráč si přečte text ve svém jazyce hry.

## 4. Příkazy s oprávněním

```lua
local params = require("lib.params")

wb.command("reward", {level = "admin", usage = wb.text("/reward name amount", "/reward jméno částka"),
                      help = wb.text("a reward for a player", "odměna hráči")},
  function(player, rest)
    local who, amount = params.parse("pi", rest)   -- hráč online a celé číslo
    if not who then return false end               -- false: ukáže se "Použití: /reward jméno částka"
    wb.player.give_gold(who, amount)
    wb.chat.broadcast(wb.player.name(who) .. wb.text(" got a reward.", " dostal odměnu."))
  end)
```

Úrovně: `"player"` (všichni), `"moderator"` (koho skript povýší: `wb.perm.set("Jmeno", "moderator")`) a `"admin"`
(admin serveru: `server.cfg`, `/op`, `/login`). Kdo úroveň nemá, příkaz nespustí.

## 5. Časovače a herní čas

```lua
wb.on("day", function(day)                     -- každý nový herní den
  wb.notify(wb.text("Market day!", "Trhový den!"))
end)

wb.timer.after(60, function() ... end)          -- za 60 skutečných sekund
wb.timer.after_hours(12, function() ... end)    -- za 12 herních hodin
```

Herní čas běží, jen když se aspoň jeden hráč hýbe nebo čeká. Události podle herního dne a hodin se proto hodí na
věci ve hře (trh, invaze), skutečné sekundy na věci mimo ni (připomínky, oznámení).

## 6. Co si skript pamatuje

Proměnné skriptu zmizí s `/reload` a s restartem serveru. Co má vydržet, patří do `wb.store`:

```lua
local wins = wb.store.ns("arena")
wins:incr(player.name)                         -- uloží se samo do server_store.txt
local n = wins:get(player.name, 0)
```

## 7. Peníze, vojáci a předměty hráče

Postava hráče patří jeho hře. Server proto:

- **čte** kopii, kterou mu hra posílá (pár sekund starou): `wb.player.gold`, `troops`, `item_count`, `info`;
- **mění** přes hru hráče: `give_gold`, `give_item`, `give_troops`, `give_xp`, `heal`. Hráč offline změnu dostane po
  příštím připojení.

Každá změna je vidět v okně admina (F9), záložka Log, jako `Lua: ...`. Meze jsou stejné jako u admin příkazů.

## 8. Co skript neumí

- zasahovat do bitvy (zásahy, smrt vojáka): bitva běží v bitevní instanci, server dostane až výsledek;
- přidat dialog nebo menu: ty jsou v modulu, který mají všichni hráči;
- číst nebo zapisovat soubory a síť: jen `wb.store` a soubory složky `scripts` (`require`, `wb.include`).

## 9. Kde hledat dál

- [lua_api.md](lua_api.md): každá událost a funkce, co je nové, co nejde.
- `scripts\examples`: devět hotových skriptů, každý s popisem nahoře.
- `scripts\lib`: pomocné funkce (`lib.util`), parametry příkazů (`lib.params`), barvy (`lib.colors`).
