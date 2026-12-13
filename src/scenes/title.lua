local C = require("src.constants")
local util = require("src.core.util")
local sfx = require("src.core.sfx")
local Starfield = require("src.ui.starfield")
local hud = require("src.ui.hud")
local devtools = require("src.core.devtools")

local Title = {}
Title.__index = Title

function Title.new(app)
  return setmetatable({ app = app, stars = Starfield.new(220, 7), t = 0 }, Title)
end

function Title:enter() self.t = 0 end

function Title:update(dt)
  self.t = self.t + dt
  self.stars:update(dt)
end

function Title:action(name)
  if name == "confirm" then
    sfx.play("select")
    self.app.scenes:switch("play")
  elseif name == "back" then
    love.event.quit()
  end
end

function Title:draw()
  local col = C.COLORS
  self.stars:draw(C.W / 2 + math.sin(self.t * 0.3) * 200, C.H / 2)

  local bob = math.sin(self.t * 1.5) * 6
  hud.text(C.TITLE, 0, 200 + bob, 96, col.player, "center")
  hud.text("collect the cores  ·  dodge the rocks  ·  keep the combo alive", 0, 320, 20, col.dim, "center")

  local blink = 0.55 + 0.45 * math.sin(self.t * 4)
  hud.text("PRESS ENTER", 0, 420, 28, { col.text[1], col.text[2], col.text[3], blink }, "center")

  hud.text("W / UP thrust    A D / LEFT RIGHT steer    SPACE dash    P pause", 0, 560, 16, col.dim, "center")
  hud.text("Gamepad: A thrust · left stick steer · X dash · Start pause", 0, 584, 16, col.dim, "center")
  hud.text("BEST  " .. util.format_score(self.app.save.best), 0, 500, 22, col.pickup, "center")

  if devtools.enabled then
    hud.text("DEBUG BUILD   `  console    [ ]  slow / fast time    F3  physics overlay",
    0, C.H - 30, 14, col.danger, "center")
  end
end

return Title
