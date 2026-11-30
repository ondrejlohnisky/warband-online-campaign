-- Parameters of a chat command, after SA-MP's sscanf (WBMP server Lua standard library, docs/lua_api.md).
--   local params = require("lib.params")
--   wb.command("pay", {usage = "/pay name amount"}, function(p, rest)
--     local who, amount = params.parse("pi", rest)
--     if not who then return false end        -- false: the core shows the usage
--     ...
--   end)
-- Letters of the format, one per parameter, in order:
--   p  a player online: a slot number or a name (its start is enough when only one fits) -> slot
--   P  any character of this world, online or not -> slot
--   i  an integer      n  a number      w  one word
--   s  the rest of the line (the last letter)
--   c  a town, castle or village (an id like town_6, a number or a part of the name) -> id
--   f  a faction (swadia, a kingdom's id, a player's name: its kingdom) -> id
--   t  a troop (swadian_knight, a part of the name) -> id      I  an item -> id
-- A letter in [] is optional: "p[i]" takes a player and maybe a number.
-- parse returns the values, or nil and the reason (in both languages) when the line does not fit.
local params = {}

local function online_player(text)
  local n = tonumber(text)
  local list = wb.player.list()
  if n and list[n] then return n end
  local lower, found = text:lower(), nil
  for slot, name in pairs(list) do
    if name:lower() == lower then return slot end
    if name:lower():sub(1, #lower) == lower then
      if found then return nil end  -- two fit: not sure which
      found = slot
    end
  end
  return found
end

local readers = {
  p = function(t) return online_player(t), "player" end,
  P = function(t) return wb.player.find(tonumber(t) or t), "character" end,
  i = function(t) return math.tointeger(tonumber(t)), "integer" end,
  n = function(t) return tonumber(t), "number" end,
  w = function(t) return t, "word" end,
  c = function(t) return wb.center.find(tonumber(t) or t), "settlement" end,
  f = function(t) return wb.faction.find(tonumber(t) or t), "faction" end,
  t = function(t) return (wb.troop.find(t)), "troop" end,
  I = function(t) return (wb.item.find(t)), "item" end,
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
          local v, what = read(word)
          if v == nil then
            return nil, wb.text("\"" .. word .. "\" is no " .. what .. ".", "\"" .. word .. "\" nesedí (" .. what .. ").")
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
