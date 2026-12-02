-- Example: a tournament announcer (Lua API reference: lua_api.en.md).
-- Each game week the server announces a tournament in a random town two days ahead, reminds the players the day
-- before, and on the day sends a merchant caravan with the prize goods there (Native's kingdom caravan). Native's own
-- tournaments and the arena work as in vanilla; this only gives the players a date and a place to meet.
-- Use it: wb.include("examples/tournament_announcement.lua") in scripts\main.lua (it only adds handlers).
--
-- Ukázka: ohlašovatel turnaje (reference Lua API: lua_api.md).
-- Každý herní týden server ohlásí turnaj v náhodném městě dva dny předem, den předem hráčům připomene a v den turnaje
-- tam pošle kupeckou karavanu s cenami (karavana království z Native). Turnaje a aréna z Native fungují jako ve
-- vanille; skript hráčům jen dává datum a místo, kde se sejít.
-- Zapnutí: wb.include("examples/tournament_announcement.lua") v scripts\main.lua (jen přidává obsluhy).
local util = require("lib.util")

local WEEK = 24 * 7
local tournament = nil  -- {town = id, name = text, day = game hour / herní hodina turnaje}

local function announce()
  local town = util.random_town()
  if not town then return end
  tournament = {town = town, name = wb.party.name(town), day = wb.time.hours() + 48}
  wb.notify(wb.text("A great tournament will be held in " .. tournament.name .. " in two days. All fighters are welcome!",
                    "Za dva dny se v " .. tournament.name .. " koná velký turnaj. Všichni bojovníci jsou vítáni!"))
end

wb.on("hour", function(hour)
  if not tournament and hour % WEEK == 8 then
    announce()
  elseif tournament and hour == tournament.day - 24 then
    wb.player.broadcast("[Server] " .. wb.text("Tomorrow: the tournament in " .. tournament.name .. ".",
                                               "Zítra: turnaj v " .. tournament.name .. "."))
  elseif tournament and hour >= tournament.day then
    wb.party.spawn("kingdom_caravan_party", 1, tournament.town)  -- the prize goods arrive / přijedou ceny
    wb.notify(wb.text("The tournament in " .. tournament.name .. " begins today!",
                      "Turnaj v " .. tournament.name .. " začíná dnes!"))
    tournament = nil
  end
end)

function onPlayerEnterCenter(player, center)
  if tournament and center.id == tournament.town then
    wb.player.send_message(player.slot, wb.text("You have arrived for the tournament. Good luck!",
                                                "Přijel jsi na turnaj. Hodně štěstí!"))
  end
end
