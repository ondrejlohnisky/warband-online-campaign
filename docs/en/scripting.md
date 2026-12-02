# How to write a server script

[Česky](../cs/scripting.md) · **English**

A guide for hosts of a Warband Online Campaign server. Lua scripts give a server its own rules, events, quests and
commands without the players installing anything. If you know SA-MP, this is the counterpart of Pawn: a game mode
(`main.lua`) and filterscripts (`examples`). Every event and function is described in the
[Lua API reference](lua_api.md).

## 1. Turning scripts on

1. The server folder (next to `wbmp-server.exe`) has a `scripts` folder. Copy `scripts\example_main.lua` to
   `scripts\main.lua`.
2. Start the server. `wbmp.log` shows `lua: scripts\main.lua loaded`.
3. After every change to the file, type `/reload` in the game's chat (as an admin) or click "Reload Lua" in the F9
   window, World tab. The world does not restart.

A script error shows up in `wbmp.log` as `lua: error in ...` with the line number. The world keeps running.

## 2. Ready-made events

`main.lua` has commented-out lines `wb.include("examples/...")`. Delete the leading `--` and use `/reload`:

```lua
wb.include("examples/welcome_rules.lua")   -- the welcome and the rules, /rules
wb.include("examples/town_tax.lua")        -- a town's tax day
```

The ready-made scripts can all run at once; they do not get in each other's way.

## 3. Your first script

A welcome and a command that shows players their gold:

```lua
wb.on("player_connect", function(player)
  wb.chat.send(player.slot, wb.text("Welcome, " .. player.name .. "!", "Vítej, " .. player.name .. "!"))
end)

wb.command("money", {help = wb.text("your purse", "tvůj měšec")}, function(player)
  local gold = wb.player.gold(player.slot)
  wb.chat.send(player.slot, wb.text("You have ", "Máš ") .. gold .. wb.text(" denars.", " denárů."))
end)
```

- `wb.on("event", function)` listens to an event. The list: [Lua API reference, section 2](lua_api.md#2-events-callbacks).
  SA-MP names work too: `function OnPlayerConnect(player) ... end`.
- `wb.command("name", options, function)` adds the command `/name`. Players see it in `/help`.
- `wb.text(english, czech)`: every player reads the text in their own game language.

## 4. Commands with permissions

```lua
local params = require("lib.params")

wb.command("reward", {level = "admin", usage = wb.text("/reward name amount", "/reward jméno částka"),
                      help = wb.text("a reward for a player", "odměna hráči")},
  function(player, rest)
    local who, amount = params.parse("pi", rest)   -- an online player and an integer
    if not who then return false end               -- false: the player sees "Usage: /reward name amount"
    wb.player.give_gold(who, amount)
    wb.chat.broadcast(wb.player.name(who) .. wb.text(" got a reward.", " dostal odměnu."))
  end)
```

Levels: `"player"` (everybody), `"moderator"` (whoever a script promotes: `wb.perm.set("Name", "moderator")`) and
`"admin"` (the server's admin: `server.cfg`, `/op`, `/login`). Players without the level cannot run the command.

## 5. Timers and game time

```lua
wb.on("day", function(day)                     -- every new game day
  wb.notify(wb.text("Market day!", "Trhový den!"))
end)

wb.timer.after(60, function() ... end)          -- in 60 real seconds
wb.timer.after_hours(12, function() ... end)    -- in 12 game hours
```

Game time runs only while at least one player moves or waits. Events by game day and hour therefore suit things in the
game (a market, an invasion), real seconds suit things outside it (reminders, announcements).

## 6. What a script remembers

A script's variables are gone after `/reload` and after a server restart. Whatever should last belongs in `wb.store`:

```lua
local wins = wb.store.ns("arena")
wins:incr(player.name)                         -- saved to server_store.txt by itself
local n = wins:get(player.name, 0)
```

## 7. A player's gold, troops and items

A player's character belongs to that player's game. The server therefore:

- **reads** the copy the game sends it (a few seconds old): `wb.player.gold`, `troops`, `item_count`, `info`;
- **changes** things through the player's game: `give_gold`, `give_item`, `give_troops`, `give_xp`, `heal`. A player
  who is offline gets the change on the next connect.

Every change is visible in the admin window (F9), Log tab, as `Lua: ...`. The limits are the same as for the admin
commands.

## 8. What a script cannot do

- step into a battle (hits, a soldier's death): the battle runs in a battle instance and the server gets only the
  result;
- add a dialog or a menu: those are in the module every player has;
- read or write files or use the network: only `wb.store` and the files of the `scripts` folder (`require`,
  `wb.include`).

## 9. Where to look next

- [Lua API reference](lua_api.md): every event and function, what is new, what does not work.
- `scripts\examples`: nine ready-made scripts, each with a description at the top.
- `scripts\lib`: helper functions (`lib.util`), command parameters (`lib.params`), colors (`lib.colors`).
