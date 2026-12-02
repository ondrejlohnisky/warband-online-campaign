-- Example: a bounty hunt on players (Lua API reference: lua_api.en.md).
-- A player puts a price on another one's head with /bounty name amount: the money leaves the payer's purse at once and
-- adds to the bounty. When the hunted player's side loses a battle against players (PvP), the players of the winning
-- side share the bounty. The bounties are kept in wb.store (over restarts); /bounties lists them.
-- Use it: wb.include("examples/bounty_hunt.lua") in scripts\main.lua.
--
-- Ukázka: lov odměn za hráče (reference Lua API: lua_api.md).
-- Hráč vypíše odměnu za hlavu jiného hráče příkazem /bounty jméno částka: peníze mu hned odejdou z měšce a přičtou se
-- k odměně. Když strana hledaného hráče prohraje bitvu proti hráčům (PvP), hráči vítězné strany si odměnu rozdělí.
-- Odměny jsou ve wb.store (přežijí restart); /bounties je vypíše.
-- Zapnutí: wb.include("examples/bounty_hunt.lua") v scripts\main.lua.
local util = require("lib.util")
local params = require("lib.params")
local colors = require("lib.colors")

local MIN, MAX = 100, 100000
local bounties = wb.store.ns("bounty_hunt")  -- <name in lowercase / jméno malými písmeny> = {name =, amount =}

wb.command("bounty", {usage = wb.text("/bounty name amount", "/bounty jméno částka"),
                      help = wb.text("a price on a player's head", "odměna za hlavu hráče")},
  function(p, rest)
    local target, amount = params.parse("Pi", rest)
    if not target or not amount then return false end
    local name = wb.player.info(target).name
    if target == p.slot then return util.tell(p.slot, "Not on yourself.", "Na sebe ne.", colors.red) end
    if amount < MIN or amount > MAX then
      return util.tell(p.slot, "The amount is " .. MIN .. " to " .. MAX .. ".", "Částka je " .. MIN .. " až " .. MAX .. ".", colors.red)
    end
    -- the world's copy of the purse is seconds old; the player's game takes only what is there (wbmp_gold_add)
    -- kopie měšce ve světě je pár sekund stará; hra hráče vezme jen tolik, kolik tam je (wbmp_gold_add)
    if (wb.player.gold(p.slot) or 0) < amount then
      return util.tell(p.slot, "You do not have that much.", "Tolik nemáš.", colors.red)
    end
    wb.player.give_gold(p.slot, -amount)
    local key = name:lower()
    local b = bounties:get(key, {name = name, amount = 0})
    b.amount = b.amount + amount
    bounties:set(key, b)
    util.announce(p.name .. " put " .. util.number(amount) .. " denars on the head of " .. name .. " (now " ..
      util.number(b.amount) .. ").", p.name .. " vypsal na hlavu " .. name .. " " .. util.number(amount) ..
      " denárů (celkem " .. util.number(b.amount) .. ").", colors.event)
  end)

wb.command("bounties", {help = wb.text("the bounties on players", "odměny za hráče")}, function(p)
  local lines = {}
  for _, key in ipairs(bounties:keys()) do
    local b = bounties:get(key)
    lines[#lines + 1] = b.name .. " " .. util.number(b.amount)
  end
  if #lines == 0 then return util.tell(p.slot, "No bounties.", "Žádné odměny.") end
  util.tell(p.slot, "Bounties: " .. table.concat(lines, ", "), "Odměny: " .. table.concat(lines, ", "))
end)

wb.on("battle_end", function(b)
  if b.kind ~= "pvp" or b.winner == nil then return end
  local winners = {}
  for _, pl in ipairs(b.players) do
    if pl.team == b.winner then winners[#winners + 1] = pl end
  end
  if #winners == 0 then return end
  for _, pl in ipairs(b.players) do
    local bounty = pl.team ~= b.winner and bounties:get(pl.name:lower())
    if bounty then
      bounties:delete(pl.name:lower())
      local share = bounty.amount // #winners
      local names = {}
      for _, w in ipairs(winners) do
        wb.player.give_gold(w.slot, share)
        names[#names + 1] = w.name
      end
      util.announce(table.concat(names, ", ") .. " beat " .. bounty.name .. " and took the bounty of " ..
        util.number(bounty.amount) .. " denars!", table.concat(names, ", ") .. " porazil " .. bounty.name ..
        " a získal odměnu " .. util.number(bounty.amount) .. " denárů!", colors.event)
    end
  end
end)
