-- Example: a few chat commands for everybody and their place in /help (WBMP server Lua, docs/lua_api.md).
-- Every command made by wb.command with a help text shows in the player's /help (only those its level allows), under
-- the server's own commands. /time, /where, /online, /me and the moderators' /mute show how commands take parameters.
-- Use it: wb.include("examples/help_commands.lua") in scripts\main.lua.
local util = require("lib.util")
local params = require("lib.params")
local colors = require("lib.colors")

local muted = {}  -- slot -> true: its chat lines go nowhere (until it leaves)

wb.command("time", {help = wb.text("the game's date", "herní datum")}, function(p)
  util.tell(p.slot, "Game time: ", "Herní čas: ")
  wb.chat.send(p.slot, util.game_time(), colors.info)
end)

wb.command("where", {usage = "/where [name]", help = wb.text("where a player is", "kde hráč je")}, function(p, rest)
  local slot = p.slot
  if rest ~= "" then
    slot = params.parse("p", rest)
    if not slot then return false end
  end
  local info = wb.player.info(slot)
  if not info then return false end
  local nearest = info.party and util.nearest_center(info.party)
  local place = info.center and wb.party.name(info.center) or (nearest and wb.text("near ", "u ") .. wb.party.name(nearest))
  wb.chat.send(p.slot, info.name .. ": " .. (place or wb.text("not on the map", "není na mapě")), colors.info)
end)

wb.command("online", {help = wb.text("players online", "hráči online")}, function(p)
  local names = {}
  for _, o in ipairs(util.online()) do names[#names + 1] = o.name end
  util.tell(p.slot, "Online (" .. #names .. "): " .. table.concat(names, ", "),
    "Online (" .. #names .. "): " .. table.concat(names, ", "))
end)

wb.command("me", {usage = "/me action", help = wb.text("an action in the third person", "akce ve třetí osobě")},
  function(p, rest)
    if rest == "" then return false end
    wb.chat.broadcast("* " .. p.name .. " " .. rest, colors.orange)
  end)

wb.command("mute", {level = "moderator", usage = "/mute name", help = wb.text("silences a player", "umlčí hráče")},
  function(p, rest)
    local slot = params.parse("p", rest)
    if not slot then return false end
    muted[slot] = not muted[slot]
    util.announce(wb.player.name(slot) .. (muted[slot] and " is muted." or " may write again."),
      wb.player.name(slot) .. (muted[slot] and " je umlčený." or " zase smí psát."))
  end)

wb.on("player_text", function(p)
  if muted[p.slot] then
    util.tell(p.slot, "You are muted.", "Jsi umlčený.", colors.red)
    return false
  end
end)

wb.on("player_disconnect", function(p) muted[p.slot] = nil end)
