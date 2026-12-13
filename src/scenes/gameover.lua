local C = require("src.constants")
local util = require("src.core.util")
local sfx = require("src.core.sfx")
local Starfield = require("src.ui.starfield")
local hud = require("src.ui.hud")

local GameOver = {}
GameOver.__index = GameOver

function  GameOver.new(app)
  return setmetatable({ app = app, stars = Starfield.new(160, 11), t = 0, stats = { score = 0, level = 1 } }, GameOver)
end

function GameOver:enter(stats)
  self.stats = stats or self.stats
  self.t = 0
end

function GameOver:update(dt)
  self.t = self.t + dt
  self.stars:update(dt)
end

function GameOver:action(name)
  if self.t < 0.6 then return end
  if name == "confirm" then
    sfx.play("select")
    self.app.scenes:switch("play")
  elseif name == "back" then
    self.app.scenes:switch("title")
  end
end

function GameOver:draw()
  local col, s = C.COLORS, self.stats
  self.stars:draw()
  hud.text("SIGNAL LOST", 0, 150, 64, col.danger, "center")
  hud.text(util.format_score(s.score), 0, 260, 80, col.text, "center")
  if s.new_best then
    hud.text("NEW BEST!", 0, 360, 28, col.pickup, "center")
  else
    hud.text("BEST " .. util.format_score(self.app.save.best), 0, 360, 24, col.dim, "center")
  end
  hud.text("reached level " .. s.level, 0, 410, 20, col.dim, "center")
  hud.text("ENTER  retry          ESC  title", 0, 520, 22, col.text, "center")
end

return GameOver

