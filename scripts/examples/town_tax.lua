-- Example: a town's tax day (Lua API reference: lua_api.en.md).
-- Every few game days one town holds a tax day for 12 game hours: each player who rides in pays a toll (a share of
-- the purse, at most TOLL_MAX), and the tolls raise the town's prosperity (Native's change_center_prosperity). The
-- player who paid the most that day is named at its end. Moderators start one at once with /taxday [town].
-- Use it: wb.include("examples/town_tax.lua") in scripts\main.lua.
--
-- Ukázka: daňový den ve městě (reference Lua API: lua_api.md).
-- Každých pár herních dní má jedno město na 12 herních hodin daňový den: každý hráč, který vjede, zaplatí mýto (podíl
-- z měšce, nejvýš TOLL_MAX), a mýto zvedne prosperitu města (change_center_prosperity z Native). Hráč, který ten den
-- zaplatil nejvíc, je na konci jmenován. Moderátoři spustí daňový den hned příkazem /taxday [město].
-- Zapnutí: wb.include("examples/town_tax.lua") v scripts\main.lua.
local util = require("lib.util")
local params = require("lib.params")
local colors = require("lib.colors")

local EVERY_DAYS, LASTS_HOURS = 4, 12
local TOLL_SHARE, TOLL_MIN, TOLL_MAX = 0.05, 20, 2000
local PER_PROSPERITY = 1000   -- each 1000 denars of tolls: +1 prosperity / každých 1000 denárů mýta: +1 prosperita
local tax = nil               -- {town =, name =, ends =, paid = {slot = amount / částka}, total =}

local function start(town)
  if tax then return false end
  town = town or util.random_town()
  if not town then return false end
  tax = {town = town, name = wb.party.name(town), ends = wb.time.hours() + LASTS_HOURS, paid = {}, total = 0}
  wb.notify(wb.text("Tax day in " .. tax.name .. ": whoever rides in pays a toll, for " .. LASTS_HOURS .. " hours.",
                    "Daňový den v " .. tax.name .. ": kdo vjede, platí mýto, " .. LASTS_HOURS .. " hodin."))
  return true
end

local function finish()
  if not tax then return end
  wb.notify_off()
  local best, most = nil, 0
  for slot, amount in pairs(tax.paid) do
    if amount > most then best, most = slot, amount end
  end
  local raised = tax.total // PER_PROSPERITY
  if raised > 0 then
    local info = wb.center.info(tax.town)
    wb.center.set_prosperity(tax.town, info.prosperity + raised)
  end
  util.announce("The tax day in " .. tax.name .. " is over: " .. util.number(tax.total) .. " denars collected" ..
    (best and (", the most from " .. wb.player.info(best).name) or "") .. ".",
    "Daňový den v " .. tax.name .. " skončil: vybráno " .. util.number(tax.total) .. " denárů" ..
    (best and (", nejvíc zaplatil " .. wb.player.info(best).name) or "") .. ".", colors.event)
  tax = nil
end

wb.on("player_enter_center", function(p, center)
  if not tax or center.id ~= tax.town or tax.paid[p.slot] then return end
  local gold = wb.player.gold(p.slot) or 0
  local toll = util.clamp(math.floor(gold * TOLL_SHARE), TOLL_MIN, TOLL_MAX)
  if gold < toll then toll = gold end
  if toll <= 0 then return end
  wb.player.give_gold(p.slot, -toll)
  tax.paid[p.slot] = toll
  tax.total = tax.total + toll
  util.tell(p.slot, "The guards of " .. tax.name .. " take a toll of " .. toll .. " denars.",
    "Stráže " .. tax.name .. " si vybraly mýto " .. toll .. " denárů.", colors.yellow)
end)

wb.on("hour", function(hour)
  if tax and hour >= tax.ends then finish()
  elseif not tax and hour % (24 * EVERY_DAYS) == 10 then start() end
end)

wb.command("taxday", {level = "moderator", usage = wb.text("/taxday [town]", "/taxday [město]"),
                      help = wb.text("starts a tax day", "spustí daňový den")},
  function(p, rest)
    local town = rest ~= "" and params.parse("c", rest) or nil
    if rest ~= "" and not town then return false end
    if not start(town) then util.tell(p.slot, "A tax day runs already.", "Daňový den už probíhá.", colors.red) end
  end)
