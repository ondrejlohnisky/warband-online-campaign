-- WBMP server script: the gamemode. Copy to scripts\main.lua next to wbmp-server.exe to use it.
-- The reference of every event and function: docs/lua_api.md (on the web: the server guide). Errors go to wbmp.log and
-- the world goes on; an admin's /reload in the chat loads this file again without restarting the world.
--
-- Events: wb.on("event", function ... end) adds a handler (any number of them, so the filterscripts below can all
-- run together). SA-MP's names work too: function OnPlayerConnect(player) ... end.
-- Texts: wb.text(english, czech) is read by every player in its own game's language.

local util = require("lib.util")      -- scripts\lib: helpers, colours, command parameters
local colors = require("lib.colors")

-- Filterscripts: each line adds one ready-made event or game mode (scripts\examples). Remove the "--" to use one.
-- wb.include("examples/welcome_rules.lua")        -- the welcome, the server's rules, /rules, /accept
-- wb.include("examples/help_commands.lua")        -- /time, /where, /online, /me, /mute
-- wb.include("examples/bounty_hunt.lua")          -- /bounty name amount: a price on a player's head (PvP)
-- wb.include("examples/town_tax.lua")             -- a town's tax day every few days
-- wb.include("examples/caravan_escort.lua")       -- /escort: escort a caravan for a reward
-- wb.include("examples/capture_the_castle.lua")   -- /ctc castle: the first players' kingdom to take it wins
-- wb.include("examples/tournament_announcement.lua")  -- a tournament announced every week
-- wb.include("examples/bounty_quest.lua")         -- a daily bounty on a band of bandits (a quest)
-- wb.include("examples/bandit_invasion.lua")      -- bandits gather around a town every few days

wb.on("game_mode_init", function(reloaded)
  wb.log("gamemode " .. (reloaded and "reloaded" or "loaded") .. ", world at " .. util.game_time())
end)

wb.on("player_connect", function(player)
  local text = player.new and wb.text("welcome to our new player ", "vítáme nového hráče ")
    or wb.text("welcome back, ", "vrátil se ")
  util.announce(text .. player.name)
end)

wb.on("player_disconnect", function(player)
  wb.chat.broadcast("[Server] " .. player.name .. wb.text(" has left", " odešel"), colors.server)
end)

-- a command of this server: everybody may use it (level "player"); it shows in /help
wb.command("date", {help = wb.text("the game's date", "herní datum")}, function(player)
  wb.chat.send(player.slot, util.game_time(), colors.info)
end)

wb.on("player_meet", function(a, b)
  return true  -- false forbids the meeting (and so PvP) of these two players
end)

wb.on("battle_start", function(battle)
  if battle.kind == "pvp" then util.announce(wb.text("Players are fighting each other!", "Hráči spolu bojují!")) end
end)

wb.on("center_captured", function(fief)
  local owner = wb.faction.name(fief.new_faction)
  util.announce(fief.name .. wb.text(" now belongs to: ", " teď patří: ") .. owner)
end)

wb.on("day", function(day)
  util.announce(wb.text("A new day: ", "Nový den: ") .. day)
end)
