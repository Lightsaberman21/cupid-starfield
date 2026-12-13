local C = require("src.constants")
local util = require("src.core.util")
local fonts = require("src.ui.fonts")

local hud = {}

local function text(str, x, y, size, color, align, width)
  love.graphics.setFont(fonts.get(size))
  love.graphics.setColor(color[1], color[2], color[3], color[4] or 1)
  love.graphics.printf(str, x, y, width or C.W, align or "left")
end
hud.text = text

function hud.draw(play)
  local col = C.COLORS
  text(util.format_score(play.score), 28, 20, 36, col.text)
  text("BEST " .. util.format_score(play.best), 0, 26, 18, col.dim, "right", C.W - 28)
  text("LEVEL " .. play.level, 0, 22, 20, col.dim, "center")

  if play.combo > 1 then
    local k = util.clamp(play.combo_timer / C.COMBO.windows, 0, 1)
    text("x" .. play.combo, 30, 66, 26, col.pickup)
    love.graphics.setColor(col.pickup[1], col.pickup[2], col.pickup[3], 0.8)
    love.graphics.rectangle("fill", 30, 98, 70 * k, 3)
  end

  for i = 1, C.PLAYER.max_hp do
    local c = i <= play.player.hp and col.player or { 0.2, 0.25, 0.35 }
    love.graphics.setColor(c[1], c[2], c[3], 1)
    love.graphics.rectangle("fill", 30 + (i - 1) * 30, C.H - 40, 22, 10, 3, 3)
  end

  local ready = 1 - play.player.dash_cd / C.PLAYER.dash_cooldown
  love.graphics.setColor(0.2, 0.25, 0.35, 1)
  love.graphics.rectangle("fill", C.W / 2 - 60, C.H - 38, 120, 6, 3, 3)
  love.graphics.setColor(col.player[1], col.player[2], col.player[3], ready >= 1 and 1 or 0.55)
  love.graphics.rectangle("fill", C.W / 2 - 60, C.H - 38, 120 * ready, 6, 3, 3)
  text("DASH", 0, C.H - 62, 14, col.dim, "center")
end

return hud
