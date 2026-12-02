-- Example: a caravan escort quest (Lua API reference: lua_api.en.md).
-- A player in a town asks /escort: a merchant caravan (Native's kingdom caravan) sets off from there to another town
-- and the player gets the quest (/quests). The caravan pays when it arrives with the player riding near it; if it is
-- destroyed or the escort leaves it for too long, the quest fails. One escort per player at a time.
-- Use it: wb.include("examples/caravan_escort.lua") in scripts\main.lua.
--
-- Ukázka: úkol doprovodit karavanu (reference Lua API: lua_api.md).
-- Hráč ve městě napíše /escort: kupecká karavana (karavana království z Native) vyrazí odtud do jiného města a hráč
-- dostane úkol (/quests). Karavana zaplatí, když dorazí a hráč jede u ní; když ji zničí nebo ji doprovod nechá
-- příliš dlouho samotnou, úkol selže. Každý hráč doprovází najednou jen jednu.
-- Zapnutí: wb.include("examples/caravan_escort.lua") v scripts\main.lua.
local util = require("lib.util")
local colors = require("lib.colors")

local QUEST = "escort"
local REWARD_GOLD, REWARD_XP = 1200, 400
local NEAR, ARRIVED, MAX_AWAY_HOURS = 5.0, 1.5, 6
local escorts = {}  -- slot -> {caravan =, to =, name =, away = hours / hodiny bez doprovodu}

local function fail(slot, en, cz)
  local e = escorts[slot]
  if not e then return end
  escorts[slot] = nil
  wb.quest.remove(slot, QUEST)
  if wb.party.exists(e.caravan) then wb.party.remove(e.caravan) end
  util.tell(slot, en, cz, colors.red)
end

wb.command("escort", {help = wb.text("escort a caravan from this town", "doprovod karavany z tohoto města")}, function(p)
  if escorts[p.slot] then
    return util.tell(p.slot, "You escort a caravan already (/quests).", "Už doprovázíš karavanu (/quests).", colors.red)
  end
  local from = wb.player.center(p.slot)
  local info = from and wb.center.info(from)
  if not info or info.kind ~= "town" then
    return util.tell(p.slot, "Ask in a town.", "Zeptej se ve městě.", colors.red)
  end
  local to
  repeat to = util.random_town() until to ~= from
  local caravan = wb.party.spawn("kingdom_caravan_party", 1, from)
  if not caravan then return util.tell(p.slot, "No caravan is ready.", "Žádná karavana není připravená.", colors.red) end
  wb.party.move(caravan, to)
  local name = wb.party.name(to)
  escorts[p.slot] = {caravan = caravan, to = to, name = name, away = 0}
  wb.quest.give(p.slot, QUEST, {
    title = wb.text("Escort the caravan to " .. name, "Doprovoď karavanu do " .. name),
    text = wb.text("Ride with the caravan from " .. info.name .. " to " .. name .. ".",
                   "Jeď s karavanou z " .. info.name .. " do " .. name .. "."),
    gold = REWARD_GOLD, xp = REWARD_XP})
end)

wb.on("hour", function()
  for slot, e in pairs(escorts) do
    local party = wb.player.party(slot)
    local near = party and wb.party.distance(party, e.caravan)
    if near and near <= NEAR then e.away = 0 else e.away = e.away + 1 end
    local left = wb.party.distance(e.caravan, e.to)
    if left and left <= ARRIVED and e.away == 0 then
      escorts[slot] = nil
      wb.quest.complete(slot, QUEST)
      wb.party.remove(e.caravan)  -- it sells its goods in town / ve městě prodá zboží
    elseif e.away > MAX_AWAY_HOURS then
      fail(slot, "You left the caravan; the merchants hired someone else.", "Opustil jsi karavanu; kupci si najali někoho jiného.")
    end
  end
end)

wb.on("party_removed", function(party)
  for slot, e in pairs(escorts) do
    if e.caravan == party then
      escorts[slot] = nil
      wb.quest.remove(slot, QUEST)
      util.tell(slot, "The caravan was lost.", "Karavana je ztracená.", colors.red)
    end
  end
end)

wb.on("player_disconnect", function(p)  -- an escort needs its rider / doprovod potřebuje svého jezdce
  local e = escorts[p.slot]
  if not e then return end
  escorts[p.slot] = nil
  wb.quest.remove(p.slot, QUEST)
  if wb.party.exists(e.caravan) then wb.party.remove(e.caravan) end
end)
