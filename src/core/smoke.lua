local input = require("src.core.input")

local smoke = { t = 0, step = 1 }

local function shot(name)
  love.graphics.captureScreenshot(function(img)
    img:encode("png", "smoke_" .. name .. ".png")
    print("[smoke] screenshot " .. name)
    end)
end

local timeline = {
  { 0.4,  function(app) shot("title") end },
  { 0.6,  function(app) app.scenes:forward("action", "confirm") end },
  { 0.8,  function() input.synthetic.thrust = true end },
  { 1.5,  function() input.synthetic.right = true end },
  { 2.2,  function() input.synthetic.right = nil end },
  { 3.0,  function(app) app.scenes:forward("action", "dash"); shot("play") end },
  { 3.5,  function() input.synthetic.left = true end },
  { 4.3,  function() input.synthetic.left = nil end },
  { 6.0,  function(app)
    local s = app.scenes.current
    print("[smoke] " .. s:dev_stats())
    shot("play2")
    end },
  { 6.5,  function(app) app.scenes:forward("action", "pause") end },
  { 6.8,  function(app) shot("pause") end },
  { 7.0,  function(app) app.scenes:forward("action", "pause") end },
  { 7.5,  function(app)
    local s = app.scenes.current
    s.player.hp, s.player.invuln = 0, 0
    s.player.dead = true
    s.score = 120
    end },
  { 9.5,  function(app) shot("gameover") end },
  { 9.8,  function(app) app.scenes:forward("action", "confirm") end },
  { 11.0, function(app)
    assert(app.scenes.name == "play", "retry should return to play")
    print("SMOKE OK")
    love.event.quit(0)
    end },
}


local cupid = rawget(_G, "cupid")
if cupid then
  local function at(t, fn)
    timeline[#timeline + 1] = { t, fn }
  end
  at(1.0, function() cupid.config.physics_show = true end)
  at(5.0, function()
    love.keyreleased("`")
    print("hello from the console")
    cupid.print("> stats()", { 200, 200, 200 })
    cupid.print("fps 60 | asteroids 4 | bodies 7", { 255, 255, 255 })
    end)
  at(5.2, function() shot("console") end)
  at(5.4, function(app)
    love.keyreleased("`")
    local scene = app.scenes.current
    scene.update = function()
      scene.update = nil
      error("injected error")
      end
    shot("error")
    love.event.push("keypressed", "c", "c", false)
    end)
  table.sort(timeline, function(a, b) return a[1] < b[1] end)
end

function smoke.update(app, dt)
  smoke.t = smoke.t + dt
  while timeline[smoke.step] and smoke.t >= timeline[smoke.step][1] do
    timeline[smoke.step][2](app)
    smoke.step = smoke.step + 1
  end
end

return smoke
