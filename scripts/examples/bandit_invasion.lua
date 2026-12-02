-- Example: a bandit invasion (Lua API reference: lua_api.en.md).
-- Every few game days bandit bands gather around a random town; the world gets a notice (players who join later see
-- it too), the players who scatter a band are named, and after two game days the rest leave again.
-- Use it: add wb.include("examples/bandit_invasion.lua") to scripts\main.lua (it only adds handlers: wb.on, wb.command).
-- /reload loads it again without a restart. Moderators and admins start one at once with /invasion.
--
-- Ukázka: nájezd banditů (reference Lua API: lua_api.md).
-- Každých pár herních dní se kolem náhodného města srotí bandy banditů; svět dostane oznámení (uvidí ho i hráči, kteří
-- se připojí později), hráči, kteří bandu rozeženou, jsou jmenováni, a po dvou herních dnech zbytek zase odtáhne.
-- Zapnutí: do scripts\main.lua přidej wb.include("examples/bandit_invasion.lua") (jen přidává obsluhy: wb.on,
-- wb.command). /reload ho načte znovu bez restartu. Moderátoři a admini spustí nájezd hned příkazem /invasion.
local util = require("lib.util")

local EVERY_HOURS = 24 * 5    -- a new invasion every 5 game days / nový nájezd každých 5 herních dní
local LASTS_HOURS = 48        -- the bands left after 2 game days go away / bandy, které zbydou po 2 dnech, odtáhnou
local BANDS_PER_INVASION = 4
local BANDS = {"forest_bandits", "mountain_bandits", "steppe_bandits", "taiga_bandits", "sea_raiders", "desert_bandits"}

local invasion = nil          -- {town = id, parties = {id = true}, left = n, ends = game hour / herní hodina konce}

local function finish(why_en, why_cz)
  if not invasion then return end
  for id in pairs(invasion.parties) do wb.party.remove(id) end
  wb.notify_off()
  wb.player.broadcast("[Server] " .. wb.text(why_en, why_cz))
  invasion = nil
end

local function start()
  if invasion then return false end
  local town = util.random_town()
  local band = BANDS[math.random(#BANDS)]
  local ids = {wb.party.spawn(band, BANDS_PER_INVASION, town)}
  if #ids == 0 then
    wb.log("invasion: no bands spawned")
    return false
  end
  invasion = {town = town, parties = {}, left = #ids, ends = wb.time.hours() + LASTS_HOURS}
  for _, id in ipairs(ids) do invasion.parties[id] = true end
  local name = wb.party.name(town)
  wb.notify(wb.text("Bandits are gathering around " .. name .. "! Scatter them before they raid the land.",
                    "Kolem " .. name .. " se srocují bandité! Rozežeňte je, než začnou plenit kraj."))
  wb.log("invasion: " .. #ids .. " bands of " .. band .. " near " .. name)
  return true
end

wb.on("hour", function(hour)
  if invasion and hour >= invasion.ends then
    finish("The bandits have left the land.", "Bandité z kraje odtáhli.")
  elseif not invasion and hour % EVERY_HOURS == 0 then
    start()
  end
end)

wb.on("party_removed", function(party, slot)
  if not invasion or not invasion.parties[party] then return end
  invasion.parties[party] = nil
  invasion.left = invasion.left - 1
  if slot > 0 then
    local who = wb.player.name(slot) or "?"
    wb.player.broadcast("[Server] " .. who .. wb.text(" scattered a band of the invaders!", " rozehnal bandu nájezdníků!"))
  end
  if invasion.left <= 0 then
    invasion = nil
    wb.notify_off()
    wb.player.broadcast("[Server] " .. wb.text("The invasion is over, the land is safe again.", "Nájezd skončil, kraj je zase v bezpečí."))
  end
end)

wb.command("invasion", {level = "moderator", help = wb.text("bandits invade a town now", "bandité hned napadnou město")},
  function(player)
    if not start() then wb.player.send_message(player.slot, wb.text("An invasion is on already.", "Nájezd už probíhá.")) end
  end)
