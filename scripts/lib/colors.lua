-- Colors of the chat lines (0xAARRGGBB), standard library of the server's Lua (lua_api.en.md).
-- Barvy řádků chatu (0xAARRGGBB), standardní knihovna Lua serveru (lua_api.md).
--   local colors = require("lib.colors")
--   wb.chat.send(slot, wb.text("Hello", "Ahoj"), colors.green)
local colors = {
  server = 0xFFFF9944,   -- the server's own lines ([Server]) / vlastní řádky serveru
  info = 0xFFAACCFF,     -- answers to commands / odpovědi na příkazy
  event = 0xFFFFCC33,    -- event notices ([Event]) / oznámení událostí
  quest = 0xFFFFDD66,    -- quests / úkoly
  private = 0xFFFFAAFF,  -- private messages / soukromé zprávy
  white = 0xFFFFFFFF,
  gray = 0xFFAAAAAA,
  red = 0xFFFF6666,
  green = 0xFF77DD77,
  blue = 0xFF7799FF,
  yellow = 0xFFFFFF66,
  orange = 0xFFFFAA44,
}

-- a color from red, green and blue (0..255 each) / barva z červené, zelené a modré (každá 0..255)
function colors.rgb(r, g, b)
  local function c(v) return math.max(0, math.min(255, math.floor(v))) end
  return 0xFF000000 | (c(r) << 16) | (c(g) << 8) | c(b)
end

return colors
