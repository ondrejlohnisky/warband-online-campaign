-- Parameters of a chat command, after SA-MP's sscanf (standard library of the server's Lua, lua_api.en.md).
--   local params = require("lib.params")
--   wb.command("pay", {usage = wb.text("/pay name amount", "/pay jméno částka")}, function(p, rest)
--     local who, amount = params.parse("pi", rest)
--     if not who then return false end        -- false: the player sees the usage
--     ...
--   end)
-- Letters of the format, one per parameter, in order:
--   p  a player online: a slot number or a name (its start is enough when only one fits) -> slot
--   P  any character of this world, online or not -> slot
--   i  an integer      n  a number      w  one word
--   s  the rest of the line (the last letter)
--   c  a town, castle or village (an id like town_6, a number or a part of the name) -> id
--   f  a faction (swadia, a kingdom's id, a player's name: their kingdom) -> id
--   t  a troop (swadian_knight, a part of the name) -> id      I  an item -> id
-- A letter in [] is optional: "p[i]" takes a player and maybe a number.
-- parse returns the values, or nil and the reason (in both languages) when the line does not fit.
--
-- Parametry příkazu chatu po vzoru sscanf ze SA-MP (standardní knihovna Lua serveru, lua_api.md).
--   if not who then return false end        -- false: hráč uvidí, jak se příkaz píše (usage)
-- Písmena formátu, jedno na parametr, v pořadí:
--   p  hráč online: číslo slotu nebo jméno (stačí začátek, když sedí jen na jednoho) -> slot
--   P  kterákoli postava tohoto světa, online i offline -> slot
--   i  celé číslo      n  číslo      w  jedno slovo
--   s  zbytek řádku (poslední písmeno)
--   c  město, hrad nebo vesnice (id jako town_6, číslo nebo část jména) -> id
--   f  frakce (swadia, id království, jméno hráče: jeho království) -> id
--   t  voják (swadian_knight, část jména) -> id      I  předmět -> id
-- Písmeno v [] je nepovinné: "p[i]" vezme hráče a možná číslo.
-- parse vrátí hodnoty, nebo nil a důvod (v obou jazycích), když řádek nesedí.
local params = {}

local function online_player(text)
  local n = tonumber(text)
  local list = wb.player.list()
  if n and list[n] then return n end
  local lower, found = text:lower(), nil
  for slot, name in pairs(list) do
    if name:lower() == lower then return slot end
    if name:lower():sub(1, #lower) == lower then
      if found then return nil end  -- two fit: not sure which / sedí dva: nevíme který
      found = slot
    end
  end
  return found
end

-- each reader returns the value and what it wanted in English and Czech / každá čtečka vrátí hodnotu a co chtěla
local readers = {
  p = function(t) return online_player(t), "a player online", "hráč online" end,
  P = function(t) return wb.player.find(tonumber(t) or t), "a character", "postava" end,
  i = function(t) return math.tointeger(tonumber(t)), "an integer", "celé číslo" end,
  n = function(t) return tonumber(t), "a number", "číslo" end,
  w = function(t) return t, "a word", "slovo" end,
  c = function(t) return wb.center.find(tonumber(t) or t), "a settlement", "sídlo" end,
  f = function(t) return wb.faction.find(tonumber(t) or t), "a faction", "frakce" end,
  t = function(t) return (wb.troop.find(t)), "a troop", "voják" end,
  I = function(t) return (wb.item.find(t)), "an item", "předmět" end,
}

function params.parse(format, line)
  local values, words = {}, {}
  for w in line:gmatch("%S+") do words[#words + 1] = w end
  local at, optional, n = 1, false, 0
  for i = 1, #format do
    local letter = format:sub(i, i)
    if letter == "[" then optional = true
    elseif letter == "]" then optional = false
    else
      n = n + 1
      if letter == "s" then
        local rest = table.concat(words, " ", at)
        if rest == "" and not optional then return nil, wb.text("Missing text.", "Chybí text.") end
        values[n] = rest ~= "" and rest or nil
        at = #words + 1
      else
        local read = readers[letter]
        if not read then error("params.parse: no letter '" .. letter .. "'", 2) end
        local word = words[at]
        if word == nil then
          if not optional then
            return nil, wb.text("Missing parameter " .. n .. ".", "Chybí parametr " .. n .. ".")
          end
        else
          local v, what_en, what_cz = read(word)
          if v == nil then
            return nil, wb.text("\"" .. word .. "\" is not " .. what_en .. ".",
                                "\"" .. word .. "\" nesedí (" .. what_cz .. ").")
          end
          values[n] = v
          at = at + 1
        end
      end
    end
  end
  return table.unpack(values, 1, n)
end

return params
