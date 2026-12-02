-- Example: a welcome message and the server's rules (Lua API reference: lua_api.en.md).
-- A new player gets the rules at once; everybody is greeted by name with the count of their visits (kept in wb.store,
-- so it survives restarts). /rules shows the rules again, /accept takes them (kept too).
-- Use it: wb.include("examples/welcome_rules.lua") in scripts\main.lua (it only adds handlers, it replaces nothing).
--
-- Ukázka: uvítání a pravidla serveru (reference Lua API: lua_api.md).
-- Nový hráč hned dostane pravidla; každý je přivítán jménem s počtem svých návštěv (ve wb.store, takže přežije
-- restart). /rules ukáže pravidla znovu, /accept je přijme (to se pamatuje taky).
-- Zapnutí: wb.include("examples/welcome_rules.lua") v scripts\main.lua (jen přidává obsluhy, nic nenahrazuje).
local util = require("lib.util")
local colors = require("lib.colors")

local RULES = {
  {"1. Be fair: no insults, no spam in the chat.", "1. Hraj fér: žádné urážky, žádný spam v chatu."},
  {"2. No attacks on a player who is AFK or just joined.", "2. Neútoč na hráče, který je AFK nebo se právě připojil."},
  {"3. Trades and promises between players are kept.", "3. Obchody a sliby mezi hráči se dodržují."},
  {"4. Problems: write to an admin (/pm).", "4. Problémy: napiš adminovi (/pm)."},
}
local visits = wb.store.ns("welcome")

local function show_rules(slot)
  util.tell(slot, "Rules of this server:", "Pravidla serveru:", colors.yellow)
  for _, line in ipairs(RULES) do util.tell(slot, line[1], line[2], colors.white) end
end

wb.on("player_connect", function(p)
  local key = p.name:lower()
  local n = visits:incr(key .. ".visits")
  if p.new or not visits:get(key .. ".accepted") then
    util.tell(p.slot, "Welcome, " .. p.name .. "! Read the rules and write /accept.",
      "Vítej, " .. p.name .. "! Přečti si pravidla a napiš /accept.", colors.green)
    show_rules(p.slot)
  else
    util.tell(p.slot, "Welcome back, " .. p.name .. " (visit " .. n .. ").",
      "Vítej zpět, " .. p.name .. " (návštěva " .. n .. ").", colors.green)
  end
end)

wb.command("rules", {help = wb.text("the server's rules", "pravidla serveru")}, function(p)
  show_rules(p.slot)
end)

wb.command("accept", {help = wb.text("you take the rules", "přijmeš pravidla")}, function(p)
  visits:set(p.name:lower() .. ".accepted", true)
  util.tell(p.slot, "Thank you, have a good game.", "Díky, ať se ti hraje dobře.", colors.green)
end)
