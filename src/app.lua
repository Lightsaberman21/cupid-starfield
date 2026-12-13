local input = require("src.core.input")
local sfx = require("src.core.sfx")
local save = require("src.core.save")
local SceneManager = require("src.core.scene_manager")
local devtools = require("src.core.devtools")
local C = require("src.constants")

local App = {}

function App.load()
  love.math.setRandomSeed(os.time())
  love.graphics.setBackgroundColor(C.COLORS.bg)
  love.graphics.setLineStyle("smooth")

  sfx.load()
  App.save = save.load()

  App.scenes = SceneManager.new()
  App.scenes:register("title", require("src.scenes.title").new(App))
  App.scenes:register("play", require("src.scenes.play").new(App))
  App.scenes:register("gameover", require("src.scenes.gameover").new(App))

  devtools.install(App)
  App.scenes:switch("title")

  if os.getenv("STARDRIFT_SMOKE") == "1" then App.smoke = require("src.core.smoke") end
end

function App.update(dt)
  if App.smoke then App.smoke.update(App, dt) end
  App.scenes:forward("update", dt)
end
function App.draw() App.scenes:forward("draw") end
function App.focus(f) App.scenes:forward("focus", f) end

function App.keypressed(key)
  if devtools.keypressed(key) then return end
  for _, action in ipairs(input.actions_for_key(key)) do
    App.scenes:forward("action", action)
  end
end

function App.gamepadpressed(_, button)
  for _, action in ipairs(input.actions_for_button(button)) do
    App.scenes:forward("action", action)
  end
end

return App
