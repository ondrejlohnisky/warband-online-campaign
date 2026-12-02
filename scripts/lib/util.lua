-- Helpers for server scripts, standard library of the server's Lua (lua_api.en.md).
-- Pomocné funkce pro skripty serveru, standardní knihovna Lua serveru (lua_api.md).
--   local util = require("lib.util")
--   util.tell(slot, "Welcome!", "Vítej!")         a line to one player in their language / řádek jednomu hráči
--   util.announce("War!", "Válka!")               a line to everybody / řádek všem
local colors = require("lib.colors")
local util = {}

-- text / text ---------------------------------------------------------------------------------------------------------------
function util.trim(s) return (s:gsub("^%s+", ""):gsub("%s+$", "")) end

function util.split(s, sep)
  local out = {}
  if sep == nil then
    for w in s:gmatch("%S+") do out[#out + 1] = w end
    return out
  end
  local from = 1
  while true do
    local at = s:find(sep, from, true)
    if not at then out[#out + 1] = s:sub(from) break end
    out[#out + 1] = s:sub(from, at - 1)
    from = at + #sep
  end
  return out
end

function util.starts_with(s, prefix) return s:sub(1, #prefix) == prefix end

-- 12345 -> "12 345" (digits in groups / číslice po skupinách)
function util.number(n)
  local s = tostring(math.floor(n))
  local sign, digits = s:match("^(-?)(%d+)$")
  if not digits then return s end
  digits = digits:reverse():gsub("(%d%d%d)", "%1 "):reverse():gsub("^ ", "")
  return sign .. digits
end

-- money in both languages / peníze v obou jazycích: util.money(1500) -> "1 500 denars" / "1 500 denárů"
function util.money(n) return wb.text(util.number(n) .. " denars", util.number(n) .. " denárů") end

-- the game's date in both languages / herní datum v obou jazycích: "day 12, 14:00" / "den 12, 14:00"
function util.game_time(hours)
  hours = hours or wb.time.hours()
  local day, hour = math.floor(hours / 24), math.floor(hours % 24)
  return wb.text(string.format("day %d, %02d:00", day, hour), string.format("den %d, %02d:00", day, hour))
end

-- chat / chat -------------------------------------------------------------------------------------------------------------------
-- one player (slot), in their game's language; cz may be nil (the English line for both)
-- jeden hráč (slot), v jazyce jeho hry; cz smí být nil (anglický řádek pro oba jazyky)
function util.tell(slot, en, cz, color)
  wb.chat.send(slot, cz and wb.text(en, cz) or en, color or colors.info)
end

-- everybody, with "[Server]" in front / všem, s "[Server]" na začátku
function util.announce(en, cz, color)
  wb.chat.broadcast("[Server] " .. (cz and wb.text(en, cz) or en), color or colors.server)
end

-- tables / tabulky -----------------------------------------------------------------------------------------------------------------
function util.copy(t)
  if type(t) ~= "table" then return t end
  local out = {}
  for k, v in pairs(t) do out[k] = util.copy(v) end
  return out
end

function util.contains(list, value)
  for _, v in ipairs(list) do
    if v == value then return true end
  end
  return false
end

function util.keys(t)
  local out = {}
  for k in pairs(t) do out[#out + 1] = k end
  table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
  return out
end

function util.count(t)
  local n = 0
  for _ in pairs(t) do n = n + 1 end
  return n
end

-- a random element of a list (nil when it is empty) / náhodný prvek seznamu (nil, když je prázdný)
function util.pick(list)
  if #list == 0 then return nil end
  return list[math.random(#list)]
end

function util.clamp(v, low, high) return math.max(low, math.min(high, v)) end

-- the world / svět ----------------------------------------------------------------------------------------------------------------
-- the online players as a list of {slot, name}, by slot / hráči online jako seznam {slot, name}, podle slotu
function util.online()
  local out = {}
  for slot, name in pairs(wb.player.list()) do out[#out + 1] = {slot = slot, name = name} end
  table.sort(out, function(a, b) return a.slot < b.slot end)
  return out
end

-- a random town (its id), optionally of a faction / náhodné město (jeho id), případně jen dané frakce
function util.random_town(faction)
  local towns = {}
  for _, id in ipairs(wb.center.list("town")) do
    if not faction or select(2, wb.center.owner(id)) == faction then towns[#towns + 1] = id end
  end
  return util.pick(towns)
end

-- the town, castle or village nearest a party or place (id, distance)
-- město, hrad nebo vesnice nejblíž družině nebo místu (id, vzdálenost)
function util.nearest_center(place, kind)
  local best, best_d = nil, math.huge
  for _, id in ipairs(wb.center.list(kind)) do
    local d = wb.party.distance(id, place)
    if d and d < best_d then best, best_d = id, d end
  end
  return best, best ~= nil and best_d or nil
end

-- the online player nearest a party or place (slot, distance), nil when nobody is on the map
-- hráč online nejblíž družině nebo místu (slot, vzdálenost), nil, když nikdo není na mapě
function util.nearest_player(place)
  local best, best_d = nil, math.huge
  for slot in pairs(wb.player.list()) do
    local party = wb.player.party(slot)
    local d = party and wb.party.distance(party, place)
    if d and d < best_d then best, best_d = slot, d end
  end
  return best, best ~= nil and best_d or nil
end

return util
