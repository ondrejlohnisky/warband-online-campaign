-- Warband Online Campaign server script: the game mode. Copy it to scripts\main.lua next to wbmp-server.exe to use it.
-- Every event and function: lua_api.en.md (Czech: lua_api.md), next to these scripts and on the website. Errors go to
-- wbmp.log and the world goes on; an admin's /reload in the chat loads this file again without restarting the world.
--
-- Events: wb.on("event", function ... end) adds a handler (any number of them, so the filterscripts below can all
-- run together). SA-MP's names work too: function OnPlayerConnect(player) ... end.
-- Texts: wb.text(english, czech) is read by every player in their own game's language.
--
-- Skript serveru Warband Online Campaign: herní režim. Zkopíruj ho jako scripts\main.lua vedle wbmp-server.exe.
-- Všechny události a funkce: lua_api.md (anglicky lua_api.en.md), vedle těchto skriptů a na webu. Chyby jdou do
-- wbmp.log a svět běží dál; /reload admina v chatu načte tento soubor znovu bez restartu světa.
--
-- Události: wb.on("událost", function ... end) přidá obsluhu (libovolně mnoho, takže filterscripty níže můžou běžet
-- všechny najednou). Jména ze SA-MP fungují taky: function OnPlayerConnect(player) ... end.
-- Texty: wb.text(anglicky, česky) si každý hráč přečte v jazyce své hry.

local util = require("lib.util")      -- scripts\lib: helpers, colors, command parameters / pomocné funkce, barvy, parametry
local colors = require("lib.colors")

-- Filterscripts: each line adds one ready-made event or game mode (scripts\examples). Remove the "--" to use one.
-- Filterscripty: každý řádek přidá jednu hotovou událost nebo herní režim (scripts\examples). Zapneš ho smazáním "--".
-- wb.include("examples/welcome_rules.lua")        -- welcome, rules, /rules, /accept / uvítání, pravidla
-- wb.include("examples/help_commands.lua")        -- /time, /where, /online, /me, /mute
-- wb.include("examples/bounty_hunt.lua")          -- /bounty: a price on a player's head (PvP) / odměna za hlavu hráče
-- wb.include("examples/town_tax.lua")             -- a town's tax day / daňový den ve městě
-- wb.include("examples/caravan_escort.lua")       -- /escort: escort a caravan / doprovod karavany
-- wb.include("examples/capture_the_castle.lua")   -- /ctc: the first players' kingdom to take it wins / dobyj hrad
-- wb.include("examples/tournament_announcement.lua")  -- a weekly tournament / turnaj každý týden
-- wb.include("examples/bounty_quest.lua")         -- a daily bounty on bandits (a quest) / denní odměna za bandity
-- wb.include("examples/bandit_invasion.lua")      -- bandits gather around a town / bandité se srocují u města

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
-- příkaz tohoto serveru: smí ho každý (úroveň "player"); ukáže se v /help
wb.command("date", {help = wb.text("the game's date", "herní datum")}, function(player)
  wb.chat.send(player.slot, util.game_time(), colors.info)
end)

wb.on("player_meet", function(a, b)
  return true  -- false forbids the meeting (and so PvP) of these two / false zakáže setkání (a tím PvP) těchto dvou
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
