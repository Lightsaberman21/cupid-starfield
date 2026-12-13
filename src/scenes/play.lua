local C = require("src.constants")
local util = require("src.core.util")
local fx = require("src.core.fx")
local sfx = require("src.core.sfx")
local save = require("src.core.save")
local Player = require("src.entities.player")
local Asteroid = require("src.entities.asteroid")
local Pickup = require("src.entities.pickup")
local Starfield = require("src.ui.starfield")
local hud = require("src.ui.hud")

local Play = {}
Play.__index = Play

function Play.new(app)
    return setmetatable({ app = app, stars = Starfield.new(200, 3) }, Play)
end


local function build_walls(world)
  local body = love.physics.newBody(world, 0, 0, "static")
  local t = 200
  local rects = {
    { C.W / 2,     -t / 2,       C.W + t * 2, t }, -- top
    { C.W / 2,     C.H + t / 2,  C.W + t * 2, t }, -- bottom
    { -t / 2,      C.H / 2,      t, C.H + t * 2 }, -- left
    { C.W + t / 2, C.H / 2,      t, C.H + t * 2 }, -- right
  }
  for _, r in ipairs(rects) do
    local shape = love.physics.newRectangleShape(body, r[1], r[2], r[3], r[4])
    shape:setRestitution(0.7)
  end
  return body
end

function Play:enter()
    love.physics.setMeter(C.PHYSICS.meter)
    self.world = love.physics.newWorld(0, 0, true)
    self.world:setCallbacks(function(a, b, contact) self:begin_contact(a, b, contact) end)
    self.walls = build_walls(self.world)
    self.player = Player.new(self.world, C.W / 2, C.H / 2)

    self.asteroids, self.telegraphs, self.pickup = {}, {}, nil
    self.score, self.combo, self.combo_timer = 0, 1, 0
    self.collected, self.level, self.time = 0, 1, 0
    self.best = self.app.save.best
    self.accum, self.spawn_timer = 0, 0.5
    self.paused, self.dying = false, nil

    fx.reset()
    self:spawn_pickup()
    for _ = 1, C.SPAWN.base do self:telegraph() end
end

function Play:leave()
    self.world, self.player, self.asteroids, self.telegraphs, self.pickup = nil, nil, {}, {}, nil
end

function Play:random_free_point(margin, min_player_dist)
    local px, py = self.player:position()
    for _ = 1, 30 do
        local x, y = util.rand(margin, C.W - margin), util.rand(margin, C.H - margin)
        if util.dist(x, y, px, py) >= min_player_dist then return x, y end
  end
    return util.rand(margin, C.W - margin), util.rand(margin, C.H - margin)
end

function Play:spawn_pickup()
    local x, y = self:random_free_point(60, 120)
    self.pickup = Pickup.new(self.world, x, y)
end

function Play:telegraph()
    local x, y = self:random_free_point(70, C.SPAWN.safe_radius)
    local max_r = math.min(C.ASTEROID.max_radius, C.ASTEROID.min_radius + 12 + self.level * 2)
    local tx, ty = util.rand(C.W * 0.3, C.W * 0.7), util.rand(C.H * 0.3, C.H * 0.7)
    local ang = math.atan2(ty - y, tx - x)
    local speed = util.rand(60, 110) + self.level * 8
    self.telegraphs[#self.telegraphs + 1] = {
        x = x, y = y, r = util.rand(C.ASTEROID.min_radius, max_r), age = 0,
        vx = math.cos(ang) * speed, vy = math.sin(ang) * speed,
  }
end

function Play:target_asteroids()
    return math.min(C.SPAWN.base + (self.level - 1) * C.SPAWN.per_level, C.SPAWN.max)
end

function Play:begin_contact(a, b)
    local ua, ub = a:getBody():getUserData(), b:getBody():getUserData()
     print("contact:", ua and ua.kind, ub and ub.kind)
    if not ua or not ub then return end
    if ua.kind ~= "player" then ua, ub = ub, ua end
    if ua.kind ~= "player" then return end
    if ub.kind == "pickup" then
        self:collect(ub.ref)
  elseif ub.kind == "asteroid" then
        ua.ref:hit()
  end
end

function Play:collect(pickup)
    if pickup.collected or self.player.dead then return end
    pickup.collected = true
    self.combo = (self.combo_timer > 0) and math.min(self.combo + 1, C.COMBO.max) or 1
    self.combo_timer = C.COMBO.window
    self.score = self.score + C.SCORE.pickup * self.combo
    self.collected = self.collected + 1

    local x, y = pickup.body:getPosition()
    fx.burst(x, y, 18, C.COLORS.pickup, 240, 0.5, 3)
    sfx.play("collect", 1 + (self.combo - 1) * 0.07)

    local level = 1 + math.floor(self.collected / C.LEVEL.every)
    if level > self.level then
        self.level = level
        sfx.play("level")
        fx.add_shake(4)
  end
end

function Play:finish()
    local new_best = self.score > self.app.save.best
    if new_best then
        self.app.save.best = self.score
        save.write(self.app.save)
  end
    self.app.scenes:switch("gameover", {
          score = self.score, level = self.level, best = self.app.save.best, new_best = new_best,
    })
end

local function clamp_speed(body, max)
    local vx, vy = body:getLinearVelocity()
    local s = math.sqrt(vx * vx + vy * vy)
    if s > max then body:setLinearVelocity(vx / s * max, vy / s * max) end
end

function Play:sweep()
    local p = self.pickup
    if p and (p.collected or p:expired()) then
        if not p.collected then self.combo, self.combo_timer = 1, 0 end
        p:destroy()
        self.pickup = nil
        self:spawn_pickup()
  end
end

function Play:update(dt)
    if self.paused then return end
    dt = math.min(dt, 0.1)
    self.time = self.time + dt
    self.stars:update(dt)
    fx.update(dt)


    local step = C.PHYSICS.step
    self.accum = self.accum + dt
    local n = 0
    while self.accum >= step and n < C.PHYSICS.max_steps do
        self.player:apply_controls()
        self.world:update(step)
        clamp_speed(self.player.body, C.PLAYER.max_speed)
        for _, a in ipairs(self.asteroids) do clamp_speed(a.body, C.ASTEROID.max_speed) end
        self.accum = self.accum - step
        n = n + 1
  end
    if n == C.PHYSICS.max_steps then self.accum = 0 end

    self.player:update(dt)
    if self.pickup then self.pickup:update(dt) end
    self:sweep()

    self.combo_timer = math.max(0, self.combo_timer - dt)
    if self.combo_timer == 0 then self.combo = 1 end

    self.spawn_timer = self.spawn_timer - dt
    if self.spawn_timer <= 0 and (#self.asteroids + #self.telegraphs) < self:target_asteroids() then
        self:telegraph()
        self.spawn_timer = C.SPAWN.interval
  end
    for i = #self.telegraphs, 1, -1 do
        local t = self.telegraphs[i]
        t.age = t.age + dt
        if t.age >= C.SPAWN.telegraph then
            self.asteroids[#self.asteroids + 1] = Asteroid.new(self.world, t.x, t.y, t.r, t.vx, t.vy)
            table.remove(self.telegraphs, i)
    end
  end

    if self.player.dead and not self.dying then
        self.dying = 1.3
        local x, y = self.player:position()
        fx.burst(x, y, 60, C.COLORS.player, 420, 1.0, 4)
        fx.add_shake(20)
        sfx.play("gameover")
  end
    if self.dying then
        self.dying = self.dying - dt
        if self.dying <= 0 then self:finish() end
  end
end

function Play:action(name)
    if self.dying then return end
    if name == "pause" or name == "back" then
        self.paused = not self.paused
  elseif self.paused then
        if name == "confirm" then self.paused = false end
        if name == "quit" then self.app.scenes:switch("title") end
  elseif name == "dash" then
        self.player:dash()
  end
end

function Play:focus(has_focus)
    if not has_focus and not self.dying then self.paused = true end
end

function Play:draw()
    local col = C.COLORS
    love.graphics.push()
    local ox, oy = fx.offset()
    love.graphics.translate(ox, oy)

    local px, py = self.player:position()
    self.stars:draw(px, py)

    love.graphics.setColor(col.wall[1], col.wall[2], col.wall[3], 0.8)
    love.graphics.setLineWidth(3)
    love.graphics.rectangle("line", 1, 1, C.W - 2, C.H - 2)
    love.graphics.setLineWidth(1)

    for _, t in ipairs(self.telegraphs) do
        local k = t.age / C.SPAWN.telegraph
        love.graphics.setColor(col.danger[1], col.danger[2], col.danger[3], 0.25 + 0.5 * k)
        love.graphics.circle("line", t.x, t.y, t.r * (1.6 - 0.6 * k))
        love.graphics.circle("fill", t.x, t.y, 3)
  end
    if self.pickup then self.pickup:draw() end
    for _, a in ipairs(self.asteroids) do a:draw() end
    self.player:draw()
    fx.draw()
    love.graphics.pop()

    hud.draw(self)

    if self.paused then
        love.graphics.setColor(0, 0, 0, 0.55)
        love.graphics.rectangle("fill", 0, 0, C.W, C.H)
        hud.text("PAUSED", 0, 270, 64, col.text, "center")
        hud.text("ENTER / P  resume          Q  quit to title", 0, 370, 22, col.dim, "center")
  end
end

function Play:dev_spawn(n)
    for _ = 1, n or 1 do self:telegraph() end
end

function Play:dev_pickup()
    if self.pickup then self.pickup.collected = true end
end

function Play:dev_stats()
    return string.format("fps %d | asteroids %d | bodies %d | particles %d | level %d | score %d",
      love.timer.getFPS(), #self.asteroids, self.world:getBodyCount(), #fx.particles, self.level, self.score)
end

return Play
