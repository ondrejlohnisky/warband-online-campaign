-- Example: capture the castle (Lua API reference: lua_api.en.md).
-- An admin names a castle with /ctc castle: the world is told, its siege is announced when it starts, and the first
-- player whose kingdom takes the castle wins the prize (gold and experience for every online player of that kingdom,
-- the most for the one nearest the castle). The event is kept in wb.store and goes on after a restart. /ctc off ends it.
-- Vanilla stays: the siege, the capture and the fief are Native's own; the script only watches and rewards.
-- Use it: wb.include("examples/capture_the_castle.lua") in scripts\main.lua.
--
-- Ukázka: dobyj hrad (reference Lua API: lua_api.md).
-- Admin určí hrad příkazem /ctc hrad: svět se to dozví, začátek obléhání se ohlásí a vyhraje první hráč, jehož
-- království hrad dobude (peníze a zkušenosti pro každého hráče online z toho království, nejvíc pro toho, kdo je
-- hradu nejblíž). Soutěž je ve wb.store a pokračuje i po restartu. /ctc off ji ukončí.
-- Vanilla zůstává: obléhání, dobytí i léno řeší Native; skript jen sleduje a odměňuje.
-- Zapnutí: wb.include("examples/capture_the_castle.lua") v scripts\main.lua.
local util = require("lib.util")
local params = require("lib.params")
local colors = require("lib.colors")

local PRIZE_GOLD, PRIZE_XP, LEADER_BONUS = 5000, 2000, 5000
local state = wb.store.ns("ctc")  -- castle = id of the castle in play / id hradu, o který se hraje

local function castle() return state:get("castle") end

wb.command("ctc", {level = "admin", usage = wb.text("/ctc castle|off", "/ctc hrad|off"),
                   help = wb.text("capture the castle", "dobyj hrad")},
  function(p, rest)
    if rest == "off" then
      state:delete("castle")
      wb.notify_off()
      return util.announce("Capture the castle is over.", "Dobývání hradu skončilo.")
    end
    local id = params.parse("c", rest)
    local info = id and wb.center.info(id)
    if not info or info.kind ~= "castle" then return false end
    state:set("castle", id)
    wb.notify(wb.text("Capture the castle: the first kingdom of players to take " .. info.name .. " wins!",
                      "Dobyj hrad: první království hráčů, které dobude " .. info.name .. ", vyhrává!"))
  end)

wb.on("siege_start", function(s)
  if s.id ~= castle() then return end
  util.announce(s.name .. " is under siege!", s.name .. " je obléhán!", colors.event)
end)

wb.on("siege_end", function(s)
  if s.id == castle() and not s.captured then
    util.announce("The siege of " .. s.name .. " is lifted.", "Obléhání " .. s.name .. " skončilo.", colors.event)
  end
end)

wb.on("center_captured", function(fief)
  if fief.id ~= castle() then return end
  local winners = {}
  for slot in pairs(wb.player.list()) do
    if wb.player.kingdom(slot) == fief.new_faction then winners[#winners + 1] = slot end
  end
  if #winners == 0 then
    return util.announce(fief.name .. " fell to " .. wb.faction.name(fief.new_faction) .. "; the event goes on.",
      fief.name .. " padl, má ho " .. wb.faction.name(fief.new_faction) .. "; soutěž pokračuje.", colors.event)
  end
  local leader = util.nearest_player(fief.id)
  for _, slot in ipairs(winners) do
    wb.player.give_gold(slot, PRIZE_GOLD + (slot == leader and LEADER_BONUS or 0))
    wb.player.give_xp(slot, PRIZE_XP)
  end
  state:delete("castle")
  wb.notify_off()
  local name = wb.faction.name(fief.new_faction)
  util.announce(name .. " took " .. fief.name .. " and wins capture the castle!",
    name .. " dobylo " .. fief.name .. " a vyhrává soutěž!", colors.event)
end)
