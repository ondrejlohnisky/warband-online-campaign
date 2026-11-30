-- Colours of the chat lines (0xAARRGGBB), WBMP server Lua standard library (docs/lua_api.md).
--   local colors = require("lib.colors")
--   wb.chat.send(slot, "Hello", colors.green)
local colors = {
  server = 0xFFFF9944,   -- the server's own lines ([Server])
  info = 0xFFAACCFF,     -- answers to commands
  event = 0xFFFFCC33,    -- event notices ([Event])
  quest = 0xFFFFDD66,    -- quests
  private = 0xFFFFAAFF,  -- private messages
  white = 0xFFFFFFFF,
  gray = 0xFFAAAAAA,
  red = 0xFFFF6666,
  green = 0xFF77DD77,
  blue = 0xFF7799FF,
  yellow = 0xFFFFFF66,
  orange = 0xFFFFAA44,
}

-- a colour of red, green and blue (0..255 each)
function colors.rgb(r, g, b)
  local function c(v) return math.max(0, math.min(255, math.floor(v))) end
  return 0xFF000000 | (c(r) << 16) | (c(g) << 8) | c(b)
end

return colors
