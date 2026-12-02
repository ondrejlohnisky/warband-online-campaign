-- Example: a bounty quest (Lua API reference: lua_api.en.md).
-- Once a game day a notorious band appears near a random town. Every online player (and everyone who joins while it
-- lasts) gets the quest; the first player whose battle on the map scatters the band gets the reward (gold and
-- experience on their own character, even when they are offline by then), the others' quests end.
-- Players see their quests with /quests. Use it: wb.include("examples/bounty_quest.lua") in scripts\main.lua.
--
-- Ukázka: úkol s odměnou za bandu (reference Lua API: lua_api.md).
-- Jednou za herní den se u náhodného města objeví proslulá banda. Každý hráč online (i každý, kdo se mezitím připojí)
-- dostane úkol; první hráč, jehož bitva na mapě bandu rozežene, dostane odměnu (peníze a zkušenosti své postavě,
-- i když už je offline), úkoly ostatních skončí.
-- Hráči vidí své úkoly příkazem /quests. Zapnutí: wb.include("examples/bounty_quest.lua") v scripts\main.lua.
local util = require("lib.util")

local QUEST = "bounty"
local REWARD_GOLD, REWARD_XP = 1500, 600
local TEMPLATE, BANDS = "mountain_bandits", 1

local bounty = nil  -- {party = id, town = name}: the band and its town / banda a její město

local function offer(slot)
  wb.quest.give(slot, QUEST, {
    title = wb.text("Bounty: the band near " .. bounty.town, "Odměna: banda u " .. bounty.town),
    text = wb.text("Find the band near " .. bounty.town .. " and scatter it.",
                   "Najdi bandu u " .. bounty.town .. " a rozežeň ji."),
    gold = REWARD_GOLD, xp = REWARD_XP})
end

local function close(winner)
  for slot in pairs(wb.player.list()) do
    if slot ~= winner then wb.quest.remove(slot, QUEST) end
  end
  bounty = nil
end

local function post()
  if bounty then return end
  local town = util.random_town()
  local id = wb.party.spawn(TEMPLATE, BANDS, town)
  if not id then return end
  bounty = {party = id, town = wb.party.name(town)}
  wb.notify(wb.text("A bounty is posted on a band near " .. bounty.town .. " (/quests).",
                    "Na bandu u " .. bounty.town .. " je vypsaná odměna (/quests)."))
  for slot in pairs(wb.player.list()) do offer(slot) end
end

wb.on("game_mode_init", function(reloaded)
  wb.log("bounty quests " .. (reloaded and "reloaded" or "loaded"))
end)

wb.on("hour", function(hour)
  if hour % 24 == 12 then post() end
end)

wb.on("player_connect", function(player)
  if bounty and not wb.quest.has(player.slot, QUEST) then offer(player.slot) end
end)

wb.on("party_removed", function(party, slot)
  if not bounty or party ~= bounty.party then return end
  wb.notify_off()
  if slot > 0 then
    wb.quest.complete(slot, QUEST)  -- the reward, announced to everybody / odměna, oznámená všem
    close(slot)
  else
    wb.player.broadcast("[Server] " .. wb.text("The band near " .. bounty.town .. " is gone; the bounty lapses.",
                                               "Banda u " .. bounty.town .. " zmizela; odměna propadá."))
    close(0)
  end
end)
