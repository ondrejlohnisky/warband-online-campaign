# Server scripts in Lua: reference

[Česky](../cs/lua_api.md) · **English**

Lua is the scripting language of a Warband Online Campaign server, much like Pawn in SA-MP: game modes, events, quests
and commands without compiling anything. This page describes every event and every function and says what works and
what does not. A short guide to get started: [scripting guide](scripting.md).

Status marks in the tables:

| Mark | Meaning |
|---|---|
| **yes** | existed before API 2 (version 0.24) and still works unchanged |
| **new** | added with API 2 (2026-11-25) |
| **planned** | possible, not done yet |
| **no** | not possible today (the entry says why) |

## 1. Where scripts run

- The script is `scripts\main.lua` next to `wbmp-server.exe`. Without it no Lua runs. Other files of the `scripts`
  folder are loaded with `wb.include("examples/x.lua")` or `require("lib.util")` (the file `scripts\lib\util.lua`,
  loaded only once).
- Lua runs only in the **world** (the server instance that holds the canonical world). Players' games and battle
  instances have no Lua.
- `/reload` (an admin in the chat, or the F9 window, World tab) stops the scripts (`game_mode_exit`) and loads them
  again. The world keeps running.
- A script error goes to `wbmp.log` (`lua: error in ...` with the line number); the world goes on. An error in one
  handler does not stop the other handlers of the same event.
- One call into Lua may run at most 20 million instructions (about 0.5 s); an endless loop ends with an error.
- Libraries: `string`, `table`, `math`, `utf8`, `coroutine`, and from `os` only `time`, `clock`, `date`. No files
  (`io`), no running programs, no network. Lasting data only through `wb.store`.
- Texts for players: `wb.text(english, czech)` returns one string from which every game takes its own language; more
  languages in a table: `wb.text{en = "Hi", cz = "Ahoj", de = "Hallo"}`. Values after the texts fill the places `%s` and
  `%d` (`wb.text("You have %d denars", "Máš %d denárů", gold)`, with a table `wb.text({en = ...}, gold)`). It may
  be joined with plain text (`wb.text("Welcome, ", "Vítej, ") .. name`), but not nested inside another `wb.text`.

### What the world knows about a player

A player's character and party belong to that player's game (the owner). The world holds a copy, which the game sends
on every change (a few seconds late). Therefore:

- **reading** (`wb.player.gold`, `troops`, `item_count`, `info`) returns the world's copy, a few seconds old;
- **changing** (`give_gold`, `give_item`, `give_troops`, `give_xp`, `heal`, `set_relation`, a fief for a player) goes
  to the player's game as a module script, just like the admin commands `/money`, `/give`, `/troops`. A player who is
  offline gets it on the next connect (the world's mailbox, it lapses after 7 game days). The world's copy shows the
  change only after that.
- `wb.player.teleport` works only for online players (their own game moves the party).

Everything a script changes on a player or in the world goes to `wbmp.log` (`lua: ...`) and to the **Log** tab of the
admin window (`Lua: ...`). The functions keep the same limits as the admin commands (at most 10,000,000 gold at once,
items 1..100, troops 1..500, experience 1..10,000,000, skipping time 0..168 h).

## 2. Events (callbacks)

### How to write them

Three equal ways, which can be mixed:

```lua
-- 1. wb.on: any number of handlers for one event (recommended: ready-made scripts can be combined)
wb.on("player_connect", function(player) ... end)

-- 2. SA-MP names: one global function
function OnPlayerConnect(player) ... end

-- 3. names of the first API version (kept for older scripts)
function onPlayerConnect(player) ... end
```

They are called in this order: the `wb.on` handlers (in the order they were added), then the function with the SA-MP
name, then the function with the first version's name. `wb.off(event, fn)` removes a handler, `wb.events()` returns the
list of event names.

Why: the `wb.on("player_connect")` names follow the Lua style and let several scripts run at once (SA-MP has
filterscripts for that); SA-MP authors know the `OnPlayerConnect` names; first-version scripts use `onPlayerConnect`.

Return values as in SA-MP:

- `player_text`, `player_meet`: returning `false` (or `0`) stops the event (nobody sees the line, the meeting does not
  happen).
- `player_command`: returning `true` (or `1`) means "handled", the line goes no further. Otherwise the world gets it
  (the built-in commands `/list`, `/pm`, admin commands).

### List

A player `p` is a table `{slot, name, new, admin}` (`new`: the character is still being created; `admin`: the world
takes the player for an admin). A settlement is `{id, name, kind = "town"|"castle"|"village", faction, lord}`.

| Event (`wb.on`) | SA-MP | First version | Arguments | Status | How the world notices |
|---|---|---|---|---|---|
| `game_mode_init` | `OnGameModeInit` | `onServerStart` | `reloaded` | yes | the first frame of the world map, again after `/reload` |
| `game_mode_exit` | `OnGameModeExit` | | `reason` (`"reload"`, `"shutdown"`) | new | `/reload`, the world shutting down; `wb.store` is written after it |
| `player_connect` | `OnPlayerConnect` | `onPlayerConnect` | `p` | yes | a player is welcomed (once per visit, not after every battle) |
| `player_disconnect` | `OnPlayerDisconnect` | `onPlayerDisconnect` | `p` | yes | disconnect |
| `player_spawn` | `OnPlayerSpawn` | | `p` | new | the player's party moved on the map for the first time after connecting |
| `player_text` | `OnPlayerText` | `onChat` | `p, text` → `false` hides it | new | a chat line without `/` (`onChat` still gets commands too) |
| `player_command` | `OnPlayerCommandText` | `onChat` | `p, text` → `true` handled | new | a line starting with `/`; `wb.command` commands come first |
| `player_enter_center` | `OnPlayerEnterTown` | `onPlayerEnterCenter` | `p, center` | yes | Native's `game_event_party_encounter` on the player's game |
| `player_leave_center` | `OnPlayerLeaveTown` | | `p, center` | new | the player's party is farther than 1.5 from the settlement it entered (the world checks once a second) |
| `player_meet` | `OnPlayerMeet` | `onPlayerMeet` | `a, b` → `false` forbids it | yes | a player rode into another player's party |
| `battle_start` | `OnBattleStart` | `onBattleStart` | `battle` | yes, extended | a joint battle sent to a battle instance |
| `battle_end` | `OnBattleEnd` | `onBattleEnd` | `battle` | yes, extended | the end of a battle session (the losses are already in the parties) |
| `siege_start` | `OnSiegeStart` | | `siege` | new | the settlement's Native slot `slot_center_is_besieged_by` was set |
| `siege_end` | `OnSiegeEnd` | | `siege` | new | that slot was cleared; `captured`: the settlement changed faction meanwhile |
| `center_captured` | `OnCenterCaptured` | `onFiefCaptured` | `fief` | yes | the settlement's faction changed (a siege, a handover, a fief) |
| `party_created` | `OnPartyCreated` | | `party` | new | a new party id in the world (only when something listens) |
| `party_removed` | `OnPartyRemoved` | `onPartyRemoved` | `party, slot` | yes, extended | a watched party (spawned, `wb.party.watch`) with the `slot` of the player who defeated it; any other party that ceased to exist with `slot` 0 |
| `hour` | `OnHour` | `onGameHour` | `hour` | yes, extended | every whole game hour exactly once (also with `/time`, `wb.time.skip`) |
| `day` | `OnDayChanged` | | `day` | new | a new game day |
| `quest_completed` | `OnQuestCompleted` | | `p, quest` | new | `wb.quest.complete` of a server quest |

The tables in detail:

- `battle`: `{session, kind = "coop"|"pvp", contingents, siege, center, players = {{slot, name, team}},
  parties = {{party, team}}}`; `battle_end` also has `result` (0 no winner, 1 team 0 won, 2 team 1 won) and `winner`
  (0 or 1, missing when nobody won). Team 0 attacks, team 1 defends.
- `siege`: the settlement table plus `besieger` (the id of the besieging party); `siege_end` also has `captured`.
- `fief`: the settlement table plus `old_faction`, `new_faction`, `old_lord`, `new_lord` (a lord is a troop id, -1
  none).
- `quest`: `{id, title, text, gold, xp}`.

What does not work (yet):

| Event | Status | Why |
|---|---|---|
| death, hit, kill in a battle (`OnPlayerDeath`, `OnPlayerTakeDamage`) | no | the battle runs in a battle instance and Lua only in the world; the world gets just the result and the losses |
| a siege by one player alone (no other players) | partly | it runs as a Native mission on the player's game under a lock; the world sees only the final state: `center_captured` comes, `siege_start`/`siege_end` do not. AI sieges and joint sieges are seen by the world. |
| Native quests (lords', village elders') completed by a player | planned | the state of Native quests is the player's private state (the game sends it as one block); the world could take it apart |
| a player in a shared scene (tavern, castle), gestures | planned | the world knows which scene a player is in; gestures are played by the player's game and the server cannot start them yet |
| custom dialogs and menus from a script | no | dialogs and menus live in the module (Module System) every player has; a script cannot add them |
| trade between players, duels, tournaments (start, end) | planned | the world runs them, but no events lead to Lua yet |

## 3. Functions

A player is given by slot (a number from 1, `p.slot`) or by character name. A party, settlement, faction, troop and item
by number (id) or by text: the module id (`town_6`, `knight_1_2`, `swadian_footman`, `sword_medieval_a`, `kingdom_1`),
a number or part of the name.

Functions that change something return `true` (or the new value) on success, and `nil` plus the reason on failure:

```lua
local ok, why = wb.player.give_gold(slot, 500)
if not ok then wb.log("failed: " .. why) end
```

An argument of the wrong type (text instead of a number and so on) is a script error.

The "How" column says what the world uses: **memory** (the engine's own records), **world script** (a module script on
the world), **player script** (a module script on the player's game), **Native** (a Native script, so lords react and
messages appear as in vanilla), **core** (the Lua core in the server), **network** (a protocol message).

### wb (general)

| Function | Description | Status | How |
|---|---|---|---|
| `wb.log(text)` | a line in `wbmp.log` | yes | |
| `wb.text(en, cz [, values...])`, `wb.text({en=..., cz=..., de=...} [, values...])` | a text in each player's game language; a language that is missing shows English | yes | |
| `wb.include(file)` | runs a `.lua` file of the `scripts` folder (no `..`, no drive), returns what the file returned | yes | |
| `require("lib.util")` | like `include`, but only once; returns the result (the module) | new | core |
| `wb.notify(text [, slot])` | an `[Event]` notice; for everybody it also stays for players who connect later | yes | network |
| `wb.notify_off()` | the notice for newly connected players ends | yes | |
| `wb.call_script(name, numbers...)` | a module script on the world, returns `reg0` (careful: no checks and no log entry) | yes | world script |
| `wb.world.script(name, numbers...)` | the same, logged | yes | world script |
| `wb.events()` | the names of all events | new | core |

### wb.player

| Function | Description | Status | How |
|---|---|---|---|
| `list()` | `{[slot] = name}` of the online players | yes | network |
| `name(slot)` | the name of an online player, otherwise `nil` | yes | |
| `each(fn)` | `fn(slot, name)` for every online player | new | core |
| `find(name)` | the slot of a character of this world (also offline), otherwise `nil` | new | memory |
| `online(player)` | is the player online? | new | |
| `is_admin(player)` | the world takes the player for an admin (server.cfg, `/op`, `/login`) | new | network |
| `info(player)` | `{slot, name, online, admin, troop, party, x, y, gold, xp, level, kingdom, center}` | new | memory, world script |
| `gold(player)` | gold (the world's copy) | new | memory |
| `give_gold(player, amount)` | adds gold (a negative amount takes it, at most what the player has) | new | player script `wbmp_gold_add` |
| `set_gold(player, amount)` | sets gold | new | player script `wbmp_gold_set` |
| `give_item(player, item [, count])` | into the inventory, 1..100 | new | player script `wbmp_item_give` |
| `take_item(player, item [, count])` | out of the inventory (as many as there are) | new | player script `wbmp_admin_take` |
| `item_count(player, item)` | how many the player has (the world's copy) | new | world script |
| `give_troops(player, troop [, count])` | soldiers into the party (not heroes), 1..500 | new | player script `wbmp_admin_troops` |
| `troops(player)` | the party's stacks `{{troop, name, count, wounded}}` | new | world script |
| `give_xp(player, xp)` | experience for the character | new | player script `wbmp_admin_xp` |
| `heal(player)` | heals the character and the wounded | new | player script `wbmp_admin_heal` |
| `teleport(player, place)` | moves the party to a settlement, party or player (online only) | new | player script `wbmp_admin_teleport` |
| `position(player)` | `x, y` of the party on the map | new | memory |
| `party(slot)` | the id of the player's party on the map | yes | memory |
| `relation(player, lord or settlement)` | the relation as Native reads it for this player | new | world script |
| `set_relation(player, lord or settlement, value [, relative])` | sets both sides (-100..100) | new | world script + player script, like `/relation` |
| `kingdom(player)` | the faction the player serves (an oath or an own kingdom), otherwise `nil` | new | world script |
| `center(player)` | the settlement the player entered and has not left yet, otherwise `nil` | new | core |
| `send_message(slot, text [, color])` | a line to one player | yes | network |
| `broadcast(text [, color])` | a line to everybody | yes | network |
| `kick(slot [, reason])` | kicks the player (who may come back) | yes | network |
| `script(slot, name, numbers...)` | a module script on the player's game (offline: after connecting) | yes | player script |
| the player's faction, skills, attributes, level (writing) | only through the admin commands `/skill`, `/attr`, `/level` | planned | the `wbmp_admin_*` scripts exist |
| equipment worn by the character, horses, prisoners | | planned | the module scripts are missing |
| killing or capturing a player on the map | | no | only by a battle or an encounter (vanilla); a script can send an AI party to attack (`wb.party.attack`) |

### wb.chat, wb.command, wb.perm

| Function | Description | Status | How |
|---|---|---|---|
| `wb.chat.send(slot, text [, color])`, `wb.chat.broadcast(text [, color])` | the same as `send_message`, `broadcast` | new | |
| `wb.command(name, [options,] fn)` | the chat command `/name`; `fn(p, rest_of_line, words)`; returning `false` shows `usage` | new | core |
| `wb.uncommand(name)` | removes a command | new | core |
| `wb.commands([slot])` | the commands the player may use, `{{name, help, usage, level}}` | new | core |
| `wb.perm.level(slot)` | 0 player, 1 moderator, 2 admin | new | core |
| `wb.perm.set(name or slot, level)` | gives a player level 0 or 1 (lasting, in `wb.store`); a script may not make an admin | new | core |
| `wb.perm.get(name)` | the level stored for a name | new | core |

Command options: `level` (`"player"`, `"moderator"`, `"admin"` or 0..2; player by default), `help` (a short
description for `/help`), `usage` (for example `"/pay name amount"`). A player without the command's level is told
they may not use it, and nothing runs. `/help` shows a player first the script commands they may use, then the
built-in ones. A script may not take `/login` or `/help`; the line `/login password` never reaches Lua (the password
could end up in the log).

An admin is only someone the world takes for an admin (`server.cfg` `admin = name`, `/op`, `/login`). Scripts make
moderators (`wb.perm.set`); a moderator does not get the built-in admin commands.

### wb.party (parties and AI)

| Function | Description | Status | How |
|---|---|---|---|
| `spawn(template or troop, count, at place)` | bandits, a caravan, an army (Native templates) or a party of soldiers; returns the id | yes | world script `wbmp_admin_spawn` |
| `attack(party, target)` | an AI party attacks a player (online) or a party | yes | world script |
| `move(party, settlement)` | an AI party travels to a settlement | yes | world script |
| `remove(party)` | removes an AI party (not a lord, not in a battle) | yes | world script |
| `find(text [, near place])`, `exists(id)`, `near(place [, max])`, `watch(id)` | searching and watching | yes | memory |
| `name(id)`, `faction(id)`, `get_position(id)` | | yes | memory, Native |
| `get_slot(id, slot)`, `set_slot(id, slot, value)` | Native slots (careful: writing is not checked) | yes | memory |
| `members(id)` | the number of men | new | world script |
| `stacks(id)` | the stacks `{{troop, name, count, wounded}}` | new | world script |
| `distance(a, b)` | the distance between two parties or places on the map | new | memory |
| wait, guard, escort (`hold`, `patrol`, `escort`) | | planned | `wbmp_admin_party_order` knows only attack and travel |
| adding and removing soldiers of an AI party | | planned | |

### wb.center (settlements)

| Function | Description | Status | How |
|---|---|---|---|
| `find(text)` | the id of a town, castle or village | new | |
| `list([kind])` | the ids of all of them, or only `"town"`, `"castle"`, `"village"` | new | world script |
| `info(settlement)` | `{id, name, kind, faction, lord, prosperity, wealth, garrison, besieged_by}` | new | world script |
| `owner(settlement)` | `lord, faction` | new | memory |
| `set_prosperity(settlement, 0..100)` | prosperity through Native's `change_center_prosperity`; returns the new value | new | Native |
| `give_lord(settlement, lord)` | a fief for a lord of a kingdom, like `/fief` (Native's `give_center_to_lord`, the settlement goes to the lord's faction) | new | Native |
| `give_player(settlement, player)` | a fief for a player who serves a kingdom (Native on the player's game) | new | player script |
| garrison (adding soldiers), buildings, market, goods | | planned | |

### wb.faction (factions and diplomacy)

| Function | Description | Status | How |
|---|---|---|---|
| `name(id)`, `get_relation(a, b)`, `set_relation(a, b, value)` | (`set_relation` is a bare write, the lords do not react) | yes | Native |
| `find(text)` | the id of a faction (`swadia`, `kingdom_1`, a player's name: the player's kingdom) | new | |
| `list()` | the living kingdoms (Native and players') | new | world script |
| `info(id)` | `{id, name, state, leader, marshal, kingdom}` | new | world script |
| `at_war(a, b)` | are they at war? | new | Native |
| `war(a, b)`, `peace(a, b)` | war and peace like `/war`, `/peace` (Native: lords, players in service, messages) | new | Native |
| king, marshal, a lord changing sides (writing) | | planned | |

### wb.troop, wb.item

| Function | Description | Status | How |
|---|---|---|---|
| `wb.troop.name(id)`, `get_slot`, `set_slot` | | yes | memory |
| `wb.troop.find(text)` | `id, name` of a soldier (not a hero) | new | |
| `wb.troop.find_lord(text)` | `id, name` of a lord, lady or companion | new | |
| `wb.item.find(text)` | `id, name` of an item | new | |

### wb.time, wb.timer

| Function | Description | Status | How |
|---|---|---|---|
| `wb.time.hours()` | the world's time in game hours (a decimal number) | yes | memory |
| `wb.time.day()` | the game day | new | memory |
| `wb.time.skip(hours)` | the world's time runs ahead (0..168), like `/time` | new | |
| `wb.timer.after(seconds, fn or "Name", args...)` | once after real seconds; returns an id | new | core |
| `wb.timer.every(seconds, fn or "Name", args...)` | repeatedly (at least 0.1 s) | new | core |
| `wb.timer.after_hours(hours, fn, ...)`, `every_hours(...)` | by game time (runs only while the world's time runs) | new | core |
| `wb.timer.cancel(id)` | cancels a timer (both kinds) | new | core |
| `wb.timer(seconds, fn [, repeat])`, `wb.cancel_timer(id)` | the first API version | yes | |

Note: the world's time runs only while at least one player moves or waits. Real-time timers run all the time.
`"Name"` is the name of a global function, like `SetTimer` in SA-MP.

### wb.quest (server quests)

| Function | Description | Status |
|---|---|---|
| `give(slot, id, {title, text, gold, xp})` | a quest for the character (the player sees it with `/quests`) | yes |
| `complete(slot, id [, announce = true])` | the reward goes to the player's game (also offline), fires `quest_completed` | yes, extended |
| `remove(slot, id)`, `list(slot)`, `has(slot, id)` | | yes |

### wb.store (lasting data)

Key and value storage for the whole server, the file `server_store.txt` next to the server. It survives `/reload` and
restarts. Values: text, numbers, true/false and tables of them (no functions, no cycles), 8 MB at most in total. It is
written 2 s after a change, on `/reload` and when the world shuts down; `wb.store.save()` writes it at once.

| Function | Description | Status |
|---|---|---|
| `get(key [, default])` | the value (a table as a copy) | new |
| `set(key, value)` | stores it (`nil` deletes); store a table again after changing it | new |
| `delete(key)`, `incr(key [, by])` | deletes; adds and returns the new number | new |
| `keys([prefix])` | the keys, sorted | new |
| `ns(name)` | a namespace: `local s = wb.store.ns("bounty")`, `s:get("x")` is `wb.store.get("bounty.x")` | new |
| `save()` | writes at once | new |

Permission levels (`wb.perm.set`) are kept in the store under `perm.<name>`.

### wb.admin

| Function | Description | Status |
|---|---|---|
| `wb.admin.log(text)` | a line in the Log tab of the admin window and in `wbmp.log` | new |

## 4. The `scripts\lib` library

| Module | Contents |
|---|---|
| `lib.util` | `trim`, `split`, `starts_with`, `number` (12 345), `money`, `game_time`, `tell(slot, en, cz [, color])`, `announce(en, cz)`, `copy`, `contains`, `keys`, `count`, `pick`, `clamp`, `online()`, `random_town([faction])`, `nearest_center(place [, kind])`, `nearest_player(place)` |
| `lib.params` | command parameters after sscanf: `params.parse("pi", rest)` → the slot of an online player, an integer; the letters `p` an online player, `P` a character, `i`, `n`, `w`, `s` (the rest of the line), `c` a settlement, `f` a faction, `t` a soldier, `I` an item, `[...]` optional |
| `lib.colors` | line colors (`server`, `info`, `event`, `quest`, `red`, `green`, ...), `rgb(r, g, b)` |

## 5. Ready-made scripts in `scripts\examples`

Each one only adds handlers (`wb.on`, `wb.command`), so several can run at once: add the line
`wb.include("examples/name.lua")` to `main.lua`.

| File | What it does |
|---|---|
| `welcome_rules.lua` | a welcome with a visit counter, the rules for new players, `/rules`, `/accept` |
| `help_commands.lua` | `/time`, `/where`, `/online`, `/me`, `/mute` for moderators |
| `bounty_hunt.lua` | `/bounty name amount`: a price on a player's head, paid to the winners of a PvP battle |
| `town_tax.lua` | a town's tax day: a toll on entering, the takings raise the prosperity; `/taxday` for moderators |
| `caravan_escort.lua` | `/escort` in a town: escorting a Native caravan to another town as a quest |
| `capture_the_castle.lua` | `/ctc castle` (admin): the first players' kingdom to take the castle wins |
| `tournament_announcement.lua` | announces a tournament in a random town every week |
| `bounty_quest.lua` | a daily bounty on a band of bandits (a quest for everybody) |
| `bandit_invasion.lua` | bandits gather around a town; `/invasion` for moderators |

## 6. Safety

- A script has no files, network or programs; data only through `wb.store`, and the other files of the `scripts`
  folder are read-only (`include`, `require`).
- Every change of a player or of the world made from Lua is in `wbmp.log` and in the Log tab of the admin window.
- The functions have the same limits as the admin commands; only `give_troops` gives soldiers, and only soldiers (not
  lords, not companions).
- Only the world makes admins; a script may give at most the moderator level.
- The password from `/login` never reaches scripts.
- Bare writes (`get_slot`/`set_slot`, `call_script`, `wb.faction.set_relation`) bypass Native; use them only when you
  know what you are doing.
