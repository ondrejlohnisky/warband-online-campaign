# Skripty serveru v Lua: reference

**Česky** · [English](../en/lua_api.md)

Lua je skriptovací jazyk serveru Warband Online Campaign, obdoba Pawn v SA-MP: herní režimy, události, úkoly a
příkazy bez překladu čehokoli. Tato stránka popisuje každou událost a každou funkci a říká, co jde a co ne.
Krátký návod pro začátek: [Jak napsat skript pro server](scripting.md).

Stav položek v tabulkách:

| Značka | Význam |
|---|---|
| **je** | bylo už před verzí API 2 (verze 0.24), funguje dál beze změny |
| **nové** | přibylo s API 2 (2026-11-25) |
| **plán** | jde udělat, zatím chybí |
| **nejde** | dnes nejde (u položky je proč) |

## 1. Kde skripty běží

- Skript je `scripts\main.lua` vedle `wbmp-server.exe`. Bez něj Lua neběží. Další soubory složky `scripts` načte
  `wb.include("examples/x.lua")` nebo `require("lib.util")` (soubor `scripts\lib\util.lua`, jen jednou).
- Lua běží jen ve **světě** (instance serveru, která drží kanonický svět). Hráčské hry ani bitevní instance Lua nemají.
- `/reload` (admin v chatu nebo v okně F9, záložka Svět) skripty ukončí (`game_mode_exit`) a načte znovu. Svět běží dál.
- Chyba ve skriptu jde do `wbmp.log` (`lua: error in ...` s číslem řádku); svět jede dál. Chyba jedné obsluhy
  nezastaví ostatní obsluhy téže události.
- Jedno volání do Lua smí udělat nejvýš 20 milionů instrukcí (asi 0,5 s); nekonečná smyčka skončí chybou.
- Knihovny: `string`, `table`, `math`, `utf8`, `coroutine`, z `os` jen `time`, `clock`, `date`. Žádné soubory
  (`io`), žádné spouštění programů, žádná síť. Trvalá data jen přes `wb.store`.
- Texty pro hráče: `wb.text(anglicky, česky)` vrátí jeden řetězec, ze kterého si každá hra vezme svůj jazyk; další jazyky
  tabulkou `wb.text{en = "Hi", cz = "Ahoj", de = "Hallo"}`. Hodnoty za texty se doplní na místa `%s` a `%d`
  (`wb.text("You have %d denars", "Máš %d denárů", gold)`, s tabulkou `wb.text({en = …}, gold)`). Smí se
  spojit s obyčejným textem (`wb.text("Vítej, ", "Vítej, ") .. jmeno`), ne vnořit do jiného `wb.text`.

### Co svět o hráči ví

Postava a družina hráče patří jeho hře (vlastník). Svět má jejich kopii, kterou hra posílá při každé změně (zpoždění
pár sekund). Proto:

- **čtení** (`wb.player.gold`, `troops`, `item_count`, `info`) vrací kopii světa, pár sekund starou;
- **změna** (`give_gold`, `give_item`, `give_troops`, `give_xp`, `heal`, `set_relation`, léno hráči) jde hře hráče
  jako skript modulu, stejně jako u admin příkazů `/money`, `/give`, `/troops`. Hráč offline ji dostane po
  příštím připojení (schránka světa, propadne po 7 herních dnech). Kopie světa ukáže změnu až potom.
- `wb.player.teleport` funguje jen pro hráče online (pohybuje družinou jeho hra).

Všechno, co skript změní na hráči nebo ve světě, jde do `wbmp.log` (`lua: ...`) a do záložky **Log** okna admina
(`Lua: ...`). Funkce drží stejné meze jako admin příkazy (peníze nejvýš 10 000 000 naráz, předměty 1..100, vojáci
1..500, zkušenosti 1..10 000 000, posun času 0..168 h).

## 2. Události (callbacky)

### Jak se píšou

Tři rovnocenné způsoby, lze je míchat:

```lua
-- 1. wb.on: libovolně mnoho obsluh jedné události (doporučeno: hotové skripty se dají kombinovat)
wb.on("player_connect", function(player) ... end)

-- 2. jména ze SA-MP: jedna globální funkce
function OnPlayerConnect(player) ... end

-- 3. jména první verze API (zůstávají kvůli starším skriptům)
function onPlayerConnect(player) ... end
```

Volá se v tomto pořadí: obsluhy `wb.on` (v pořadí registrace), pak funkce se jménem SA-MP, pak funkce se jménem první
verze. `wb.off(udalost, fn)` obsluhu odebere, `wb.events()` vrátí seznam jmen událostí.

Proč tak: jména `wb.on("player_connect")` jsou v duchu Lua a dovolí víc skriptů najednou (v SA-MP to řeší
filterscripty); jména `OnPlayerConnect` znají autoři ze SA-MP; jména `onPlayerConnect` používají skripty první verze.

Návratové hodnoty jako v SA-MP:

- `player_text`, `player_meet`: vrácené `false` (nebo `0`) událost zastaví (řádek se nikomu neukáže, setkání nebude).
- `player_command`: vrácené `true` (nebo `1`) znamená „vyřízeno", řádek dál nejde. Jinak ho dostane svět (vestavěné
  příkazy `/list`, `/pm`, admin příkazy).

### Seznam

Hráč `p` je tabulka `{slot, name, new, admin}` (`new`: postava se teprve vytváří; `admin`: svět ho bere za admina).
Sídlo je `{id, name, kind = "town"|"castle"|"village", faction, lord}`.

| Událost (`wb.on`) | SA-MP | První verze | Argumenty | Stav | Jak to svět pozná |
|---|---|---|---|---|---|
| `game_mode_init` | `OnGameModeInit` | `onServerStart` | `reloaded` | je | první snímek mapy světa, po `/reload` znovu |
| `game_mode_exit` | `OnGameModeExit` | | `reason` (`"reload"`, `"shutdown"`) | nové | `/reload`, konec světa; potom se zapíše `wb.store` |
| `player_connect` | `OnPlayerConnect` | `onPlayerConnect` | `p` | je | přivítání hráče (jednou za návštěvu, ne po každé bitvě) |
| `player_disconnect` | `OnPlayerDisconnect` | `onPlayerDisconnect` | `p` | je | odpojení |
| `player_spawn` | `OnPlayerSpawn` | | `p` | nové | jeho družina se po připojení poprvé pohnula na mapě (zpráva PlayerMotion) |
| `player_text` | `OnPlayerText` | `onChat` | `p, text` → `false` skryje | nové | řádek chatu bez `/` (`onChat` dostává dál i příkazy) |
| `player_command` | `OnPlayerCommandText` | `onChat` | `p, text` → `true` vyřízeno | nové | řádek s `/`; příkazy `wb.command` mají přednost |
| `player_enter_center` | `OnPlayerEnterTown` | `onPlayerEnterCenter` | `p, center` | je | Native `game_event_party_encounter` na hře hráče (op `wbmp_center_entered`) |
| `player_leave_center` | `OnPlayerLeaveTown` | | `p, center` | nové | družina hráče je dál než 1,5 od sídla, kam vjela (svět kontroluje jednou za sekundu) |
| `player_meet` | `OnPlayerMeet` | `onPlayerMeet` | `a, b` → `false` zakáže | je | hráč vjel do družiny jiného hráče |
| `battle_start` | `OnBattleStart` | `onBattleStart` | `battle` | je, rozšířeno | společná bitva poslaná bitevní instanci |
| `battle_end` | `OnBattleEnd` | `onBattleEnd` | `battle` | je, rozšířeno | konec relace bitvy (ztráty už v družinách) |
| `siege_start` | `OnSiegeStart` | | `siege` | nové | slot sídla `slot_center_is_besieged_by` (Native) se nastavil |
| `siege_end` | `OnSiegeEnd` | | `siege` | nové | ten slot se vynuloval; `captured`: sídlo mezitím změnilo frakci |
| `center_captured` | `OnCenterCaptured` | `onFiefCaptured` | `fief` | je | frakce sídla se změnila (obléhání, předání, léno) |
| `party_created` | `OnPartyCreated` | | `party` | nové | nové id družiny ve světě (jen když ji někdo poslouchá) |
| `party_removed` | `OnPartyRemoved` | `onPartyRemoved` | `party, slot` | je, rozšířeno | sledovaná družina (spawn, `wb.party.watch`) se `slot` hráče, který ji porazil; jinak každá zaniklá družina se `slot` 0 |
| `hour` | `OnHour` | `onGameHour` | `hour` | je, rozšířeno | každá celá herní hodina právě jednou (i při `/time`, `wb.time.skip`) |
| `day` | `OnDayChanged` | | `day` | nové | nový herní den |
| `quest_completed` | `OnQuestCompleted` | | `p, quest` | nové | `wb.quest.complete` úkolu serveru |

Podrobnosti tabulek:

- `battle`: `{session, kind = "coop"|"pvp", contingents, siege, center, players = {{slot, name, team}},
  parties = {{party, team}}}`; u `battle_end` navíc `result` (0 bez vítěze, 1 vyhrál tým 0, 2 vyhrál tým 1) a
  `winner` (0 nebo 1, bez vítěze chybí). Tým 0 útočí, tým 1 brání.
- `siege`: tabulka sídla a `besieger` (id obléhající družiny); u `siege_end` ještě `captured`.
- `fief`: tabulka sídla a `old_faction`, `new_faction`, `old_lord`, `new_lord` (lord je id troopu, -1 žádný).
- `quest`: `{id, title, text, gold, xp}`.

Co (zatím) nejde:

| Událost | Stav | Proč |
|---|---|---|
| smrt, zásah, zabití v bitvě (`OnPlayerDeath`, `OnPlayerTakeDamage`) | nejde | bitva běží v bitevní instanci, Lua je jen ve světě; svět dostane až výsledek a ztráty |
| obléhání jen jednoho hráče (bez dalších hráčů) | částečně | běží jako mise Native na hře hráče pod zámkem; svět vidí až konečný stav: `center_captured` přijde, `siege_start`/`siege_end` ne. Obléhání AI a společná obléhání svět vidí. |
| úkoly Native (lordů, starostů) splněné hráčem | plán | stav úkolů Native je soukromý stav hráče (posílá ho jeho hra jako jeden blok); šlo by ho rozebrat ve světě |
| hráč ve společné scéně (krčma, hrad), gesta | plán | svět ví, ve které scéně hráč je; gesta hraje hra hráče, ze serveru je zatím nic nespouští |
| vlastní dialogy a menu ze skriptu | nejde | dialogy a menu jsou v modulu (Module System), který mají všichni hráči; skript je nemůže přidat |
| obchod mezi hráči, souboj, turnaj (začátek, konec) | plán | svět je řídí, události do Lua zatím nevedou |

## 3. Funkce

Hráč se zadává slotem (číslo od 1, `p.slot`) nebo jménem postavy. Družina, sídlo, frakce, troop a předmět číslem
(id) nebo textem: id modulu (`town_6`, `knight_1_2`, `swadian_footman`, `sword_medieval_a`, `kingdom_1`), číslo
nebo část jména.

Funkce, které něco mění, vracejí při úspěchu `true` (nebo novou hodnotu), při chybě `nil` a důvod:

```lua
local ok, why = wb.player.give_gold(slot, 500)
if not ok then wb.log("nevyšlo: " .. why) end
```

Chybný typ argumentu (text místo čísla a podobně) je chyba skriptu.

Sloupec „Jak" říká, čím to svět dělá: **paměť** (přímo záznamy enginu), **skript světa**
, **skript hráče** (skript modulu na hře hráče, zpráva ClientCall),
**Native** (skript Native, tedy reakce lordů a zprávy jako ve vanille), **jádro**, **síť** (zpráva protokolu).

### wb (obecné)

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `wb.log(text)` | řádek do `wbmp.log` | je | |
| `wb.text(en, cz [, hodnoty…])`, `wb.text({en=…, cz=…, de=…} [, hodnoty…])` | text v jazyce hry každého hráče; jazyk, který chybí, ukáže angličtinu | je | |
| `wb.include(soubor)` | spustí `.lua` složky `scripts` (bez `..`, bez disku), vrátí, co soubor vrátil | je | |
| `require("lib.util")` | jako `include`, jen jednou; vrátí výsledek (modul) | nové | jádro |
| `wb.notify(text [, slot])` | oznámení `[Událost]`; všem zůstane i pro později připojené | je | síť |
| `wb.notify_off()` | oznámení pro nově připojené skončí | je | |
| `wb.call_script(jmeno, čísla...)` | skript modulu na světě, vrátí `reg0` (pozor: bez kontroly a bez záznamu) | je | skript světa |
| `wb.world.script(jmeno, čísla...)` | totéž se záznamem v logu | je | skript světa |
| `wb.events()` | jména všech událostí | nové | jádro |

### wb.player

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `list()` | `{[slot] = jméno}` hráčů online | je | síť |
| `name(slot)` | jméno hráče online, jinak `nil` | je | |
| `each(fn)` | `fn(slot, jméno)` pro každého online | nové | jádro |
| `find(jméno)` | slot postavy tohoto světa (i offline), jinak `nil` | nové | paměť |
| `online(hráč)` | je online? | nové | |
| `is_admin(hráč)` | svět ho bere za admina (server.cfg, `/op`, `/login`) | nové | síť |
| `info(hráč)` | `{slot, name, online, admin, troop, party, x, y, gold, xp, level, kingdom, center}` | nové | paměť, skript světa |
| `gold(hráč)` | peníze (kopie světa) | nové | paměť |
| `give_gold(hráč, částka)` | přidá (záporná: vezme, nejvýš co má) | nové | skript hráče `wbmp_gold_add` |
| `set_gold(hráč, částka)` | nastaví | nové | skript hráče `wbmp_gold_set` |
| `give_item(hráč, předmět [, počet])` | do inventáře, 1..100 | nové | skript hráče `wbmp_item_give` |
| `take_item(hráč, předmět [, počet])` | z inventáře (kolik tam je) | nové | skript hráče `wbmp_admin_take` |
| `item_count(hráč, předmět)` | kolik kusů má (kopie světa) | nové | skript světa |
| `give_troops(hráč, troop [, počet])` | vojáci do družiny (ne hrdinové), 1..500 | nové | skript hráče `wbmp_admin_troops` |
| `troops(hráč)` | oddíly družiny `{{troop, name, count, wounded}}` | nové | skript světa |
| `give_xp(hráč, xp)` | zkušenosti postavě | nové | skript hráče `wbmp_admin_xp` |
| `heal(hráč)` | vyléčí postavu a raněné | nové | skript hráče `wbmp_admin_heal` |
| `teleport(hráč, místo)` | družina k sídlu, družině nebo hráči (jen online) | nové | skript hráče `wbmp_admin_teleport` |
| `position(hráč)` | `x, y` družiny na mapě | nové | paměť |
| `party(slot)` | id družiny hráče na mapě | je | paměť |
| `relation(hráč, lord nebo sídlo)` | vztah, jak ho Native čte pro tohoto hráče | nové | skript světa |
| `set_relation(hráč, lord nebo sídlo, hodnota [, relativně])` | nastaví (-100..100) obě strany | nové | skript světa + skript hráče, jako `/relation` |
| `kingdom(hráč)` | frakce, které slouží (přísaha nebo vlastní království), jinak `nil` | nové | skript světa |
| `center(hráč)` | sídlo, kam vjel a ještě neodjel, jinak `nil` | nové | jádro |
| `send_message(slot, text [, barva])` | řádek jednomu hráči | je | síť |
| `broadcast(text [, barva])` | řádek všem | je | síť |
| `kick(slot [, důvod])` | vyhodí (vrátit se může) | je | síť |
| `script(slot, jméno, čísla...)` | skript modulu na hře hráče (offline: po připojení) | je | skript hráče |
| frakce hráče, dovednosti, atributy, úroveň (zápis) | jen přes admin příkazy `/skill`, `/attr`, `/level` | plán | skripty `wbmp_admin_*` existují |
| vybavení na postavě, koně, zajatci | | plán | skripty modulu chybí |
| zabít, zajmout hráče na mapě | | nejde | jen bitvou nebo setkáním (vanilla); skript může poslat AI družinu útočit (`wb.party.attack`) |

### wb.chat, wb.command, wb.perm

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `wb.chat.send(slot, text [, barva])`, `wb.chat.broadcast(text [, barva])` | totéž co `send_message`, `broadcast` | nové | |
| `wb.command(jméno, [volby,] fn)` | příkaz chatu `/jméno`; `fn(p, zbytek_řádku, slova)`; vrácené `false` ukáže `usage` | nové | jádro |
| `wb.uncommand(jméno)` | příkaz odebere | nové | jádro |
| `wb.commands([slot])` | příkazy, které hráč smí, `{{name, help, usage, level}}` | nové | jádro |
| `wb.perm.level(slot)` | 0 hráč, 1 moderátor, 2 admin | nové | jádro |
| `wb.perm.set(jméno nebo slot, úroveň)` | dá hráči úroveň 0 nebo 1 (trvale, ve `wb.store`); admina skript udělat nesmí | nové | jádro |
| `wb.perm.get(jméno)` | úroveň uložená pro jméno | nové | jádro |

Volby příkazu: `level` (`"player"`, `"moderator"`, `"admin"` nebo 0..2; výchozí hráč), `help` (krátký popis do `/help`),
`usage` (např. `"/pay jméno částka"`). Příkaz s vyšší úrovní hráč dostane odpověď „nesmíš" a nic se nespustí.
`/help` ukáže hráči nejdřív příkazy skriptů, které smí, pak vestavěné. `/login` a `/help` si skript vzít nesmí; řádek
`/login heslo` se do Lua vůbec nedostane (heslo by šlo zapsat do logu).

Admin je jen ten, koho za admina bere svět (`server.cfg` `admin = jméno`, `/op`, `/login`). Moderátora dělají skripty
(`wb.perm.set`); vestavěné admin příkazy moderátor nemá.

### wb.party (družiny a AI)

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `spawn(šablona nebo troop, počet, u místa)` | bandité, karavana, armáda (šablony Native) nebo družina vojáků; vrátí id | je | skript světa `wbmp_admin_spawn` |
| `attack(družina, cíl)` | AI družina napadne hráče (online) nebo družinu | je | skript světa |
| `move(družina, sídlo)` | AI družina jede k sídlu | je | skript světa |
| `remove(družina)` | odstraní AI družinu (ne lorda, ne v bitvě) | je | skript světa |
| `find(text [, u místa])`, `exists(id)`, `near(místo [, max])`, `watch(id)` | hledání a sledování | je | paměť |
| `name(id)`, `faction(id)`, `get_position(id)` | | je | paměť, Native |
| `get_slot(id, slot)`, `set_slot(id, slot, hodnota)` | sloty Native (pozor: zápis bez kontroly) | je | paměť |
| `members(id)` | počet mužů | nové | skript světa |
| `stacks(id)` | oddíly `{{troop, name, count, wounded}}` | nové | skript světa |
| `distance(a, b)` | vzdálenost dvou družin nebo míst na mapě | nové | paměť |
| čekat, hlídat, doprovázet (`hold`, `patrol`, `escort`) | | plán | `wbmp_admin_party_order` umí jen útok a cestu |
| přidat a odebrat vojáky AI družině | | plán | |

### wb.center (sídla)

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `find(text)` | id města, hradu nebo vesnice | nové | |
| `list([druh])` | id všech, nebo jen `"town"`, `"castle"`, `"village"` | nové | skript světa |
| `info(sídlo)` | `{id, name, kind, faction, lord, prosperity, wealth, garrison, besieged_by}` | nové | skript světa |
| `owner(sídlo)` | `lord, frakce` | nové | paměť |
| `set_prosperity(sídlo, 0..100)` | prosperita Native skriptem `change_center_prosperity`; vrátí novou | nové | Native |
| `give_lord(sídlo, lord)` | léno lordovi království jako `/fief` (Native `give_center_to_lord`, sídlo přejde k jeho frakci) | nové | Native |
| `give_player(sídlo, hráč)` | léno hráči, který slouží království (Native na jeho hře) | nové | skript hráče |
| posádka (přidat vojáky), budovy, trh, zboží | | plán | |

### wb.faction (frakce a diplomacie)

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `name(id)`, `get_relation(a, b)`, `set_relation(a, b, hodnota)` | (`set_relation` je holý zápis bez reakce lordů) | je | Native |
| `find(text)` | id frakce (`swadia`, `kingdom_1`, jméno hráče: jeho království) | nové | |
| `list()` | živá království (Native i hráčská) | nové | skript světa |
| `info(id)` | `{id, name, state, leader, marshal, kingdom}` | nové | skript světa |
| `at_war(a, b)` | jsou ve válce? | nové | Native |
| `war(a, b)`, `peace(a, b)` | válka a mír jako `/war`, `/peace` (Native: lordi, hráči ve službě, zprávy) | nové | Native |
| král, maršál, přeběhnutí lorda (zápis) | | plán | |

### wb.troop, wb.item

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `wb.troop.name(id)`, `get_slot`, `set_slot` | | je | paměť |
| `wb.troop.find(text)` | `id, jméno` vojáka (ne hrdiny) | nové | |
| `wb.troop.find_lord(text)` | `id, jméno` lorda, dámy, společníka | nové | |
| `wb.item.find(text)` | `id, jméno` předmětu | nové | |

### wb.time, wb.timer

| Funkce | Popis | Stav | Jak |
|---|---|---|---|
| `wb.time.hours()` | čas světa v herních hodinách (desetinné číslo) | je | paměť |
| `wb.time.day()` | herní den | nové | paměť |
| `wb.time.skip(hodiny)` | čas světa poběží napřed (0..168), jako `/time` | nové | |
| `wb.timer.after(sekundy, fn nebo "Jmeno", args...)` | jednou po reálných sekundách; vrátí id | nové | jádro |
| `wb.timer.every(sekundy, fn nebo "Jmeno", args...)` | opakovaně (nejméně 0,1 s) | nové | jádro |
| `wb.timer.after_hours(hodiny, fn, ...)`, `every_hours(...)` | podle herního času (běží jen, když běží čas světa) | nové | jádro |
| `wb.timer.cancel(id)` | zruší (oba druhy) | nové | jádro |
| `wb.timer(sekundy, fn [, opakovat])`, `wb.cancel_timer(id)` | první verze API | je | |

Pozor: čas světa běží, jen když se aspoň jeden hráč hýbe nebo čeká. Reálné časovače běží pořád.
`"Jmeno"` je jméno globální funkce, jako `SetTimer` v SA-MP.

### wb.quest (úkoly serveru)

| Funkce | Popis | Stav |
|---|---|---|
| `give(slot, id, {title, text, gold, xp})` | úkol postavě (hráč vidí `/quests`) | je |
| `complete(slot, id [, oznámit = true])` | odměna na hru hráče (i offline), spustí `quest_completed` | je, rozšířeno |
| `remove(slot, id)`, `list(slot)`, `has(slot, id)` | | je |

### wb.store (trvalá data)

Klíč–hodnota pro celý server, soubor `server_store.txt` vedle serveru. Přežije `/reload` i restart. Hodnoty: text,
číslo, pravda/nepravda a tabulky z nich (bez funkcí, bez cyklů), nejvýš 8 MB celkem. Zapisuje se 2 s po změně, při
`/reload` a na konci světa; `wb.store.save()` zapíše hned.

| Funkce | Popis | Stav |
|---|---|---|
| `get(klíč [, výchozí])` | hodnota (tabulka jako kopie) | nové |
| `set(klíč, hodnota)` | uloží (`nil` smaže); tabulku po úpravě ulož znovu | nové |
| `delete(klíč)`, `incr(klíč [, o])` | smaže; přičte a vrátí nové číslo | nové |
| `keys([předpona])` | klíče seřazené | nové |
| `ns(jméno)` | jmenný prostor: `local s = wb.store.ns("bounty")`, `s:get("x")` je `wb.store.get("bounty.x")` | nové |
| `save()` | zapíše hned | nové |

Úrovně oprávnění (`wb.perm.set`) jsou ve store pod `perm.<jméno>`.

### wb.admin

| Funkce | Popis | Stav |
|---|---|---|
| `wb.admin.log(text)` | řádek do záložky Log okna admina a do `wbmp.log` | nové |

## 4. Knihovna `scripts\lib`

| Modul | Obsah |
|---|---|
| `lib.util` | `trim`, `split`, `starts_with`, `number` (12 345), `money`, `game_time`, `tell(slot, en, cz [, barva])`, `announce(en, cz)`, `copy`, `contains`, `keys`, `count`, `pick`, `clamp`, `online()`, `random_town([frakce])`, `nearest_center(místo [, druh])`, `nearest_player(místo)` |
| `lib.params` | parametry příkazu po vzoru sscanf: `params.parse("pi", zbytek)` → slot hráče online, celé číslo; písmena `p` hráč online, `P` postava, `i`, `n`, `w`, `s` (zbytek řádku), `c` sídlo, `f` frakce, `t` voják, `I` předmět, `[...]` nepovinné |
| `lib.colors` | barvy řádků (`server`, `info`, `event`, `quest`, `red`, `green`, ...), `rgb(r, g, b)` |

## 5. Hotové skripty `scripts\examples`

Každý jen přidává obsluhy (`wb.on`, `wb.command`), takže jich jde zapnout víc najednou: v `main.lua` řádek
`wb.include("examples/jmeno.lua")`.

| Soubor | Co dělá |
|---|---|
| `welcome_rules.lua` | uvítání se čítačem návštěv, pravidla novým hráčům, `/rules`, `/accept` |
| `help_commands.lua` | `/time`, `/where`, `/online`, `/me`, moderátorský `/mute` |
| `bounty_hunt.lua` | `/bounty jméno částka`: odměna za hlavu hráče, vyplatí se vítězům PvP bitvy |
| `town_tax.lua` | daňový den ve městě: mýto při vjezdu, výnos zvedne prosperitu; `/taxday` pro moderátory |
| `caravan_escort.lua` | `/escort` ve městě: doprovod karavany Native do jiného města jako úkol |
| `capture_the_castle.lua` | `/ctc hrad` (admin): první království hráčů, které hrad dobude, vyhrává |
| `tournament_announcement.lua` | každý týden ohlásí turnaj v náhodném městě |
| `bounty_quest.lua` | denně odměna za bandu banditů (úkol pro všechny) |
| `bandit_invasion.lua` | bandité se srocují kolem města; `/invasion` pro moderátory |


## 6. Bezpečnost

- Skript nemá soubory, síť ani programy; data jen přes `wb.store`, ostatní soubory složky `scripts` jen ke čtení
  (`include`, `require`).
- Každá změna hráče nebo světa z Lua je v `wbmp.log` a v záložce Log okna admina.
- Meze funkcí jsou stejné jako u admin příkazů; vojáky dává jen `give_troops` a jen vojáky (ne lordy, ne společníky).
- Admina dělá jen svět; skript smí dát nejvýš úroveň moderátora.
- Heslo z `/login` se do skriptů nedostane.
- Holé zápisy (`get_slot`/`set_slot`, `call_script`, `wb.faction.set_relation`) obcházejí Native; používej je, jen
  když víš, co děláš.
