local C = require("src.constants")
local util = require("src.core.util")
local input = require("src.core.input")
local fx = require("src.core.fx")
local sfx = require("src.core.sfx")

local P = C.PLAYER
local Player = {}
Player.__index = Player

function Player.new(world, x, y)
  local self = setmetatable({}, Player)
  self.body = love.physics.newBody(world, x, y, "dynamic")
  self.body:setLinearDamping(P.linear_damping)
  self.body:setAngle(-math.pi / 2)
  self.shape = love.physics.newCircleShape(self.body, P.radius)
  self.shape:setDensity(P.density)
  self.shape:setRestitution(0.4)
  self.body:setUserData({ kind = "player", ref = self })

  self.hp = P.max_hp
  self.invuln = 1.0
  self.dash_cd = 0
  self.thrusting = false
  self.dead = false
  self.god = false
  self.body:setBullet(true)
  return self
end

function Player:position() return self.body:getPosition() end


function Player:apply_controls()
  if self.dead then return end
  self.body:setAngularVelocity(input.turn() * P.turn_speed)
  self.thrusting = input.down("thrust")
  if self.thrusting then
    local a = self.body:getAngle()
    local f = P.thrust * self.body:getMass()
    self.body:applyForce(math.cos(a) * f, math.sin(a) * f)
  end
end

function Player:dash()
  if self.dead or self.dash_cd > 0 then return false end
  local a = self.body:getAngle()
  local j = P.dash_speed * self.body:getMass()
  self.body:applyLinearImpulse(math.cos(a) * j, math.sin(a) * j)
  self.dash_cd = P.dash_cooldown
  self.invuln = math.max(self.invuln, 0.3)
  local x, y = self:position()
  fx.burst(x, y, 14, C.COLORS.player, 260, 0.35, 3)
  sfx.play("dash")
  return true
end

function Player:hit()
  if self.dead or self.invuln > 0 or self.god then return false end
  self.hp = self.hp - 1
  self.invuln = P.invuln_time
  local x, y = self:position()
  fx.burst(x, y, 26, C.COLORS.danger, 320, 0.6, 3.5)
  fx.add_shake(12)
  sfx.play("hit")
  if self.hp <= 0 then self.dead = true end
  return true
end

function Player:update(dt)
  self.invuln = math.max(0, self.invuln - dt)
  self.dash_cd = math.max(0, self.dash_cd - dt)
  if self.thrusting and not self.dead then
    local x, y = self:position()
    local a = self.body:getAngle()
    local bx, by = x - math.cos(a) * P.radius, y - math.sin(a) * P.radius
    local vx, vy = self.body:getLinearVelocity()
    for _ = 1, 2 do
      local spread = util.rand(-0.35, 0.35)
      local s = util.rand(120, 220)
      fx.emit(bx, by, vx * 0.3 - math.cos(a + spread) * s, vy * 0.3 - math.sin(a + spread) * s,
      util.rand(0.2, 0.4), util.rand(1.5, 3), C.COLORS.flame)
    end
  end
end

function Player:draw()
  if self.dead then return end
  local x, y = self:position()
  local a = self.body:getAngle()
  local alpha = 1
  if self.invuln > 0 and math.floor(self.invuln * 18) % 2 == 0 then alpha = 0.35 end
  local c = C.COLORS.player

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(a)
  love.graphics.setColor(c[1], c[2], c[3], 0.12 * alpha)
  love.graphics.circle("fill", 0, 0, P.radius * 2.2)
  if self.thrusting then
    local f = util.rand(0.8, 1.3)
    love.graphics.setColor(C.COLORS.flame[1], C.COLORS.flame[2], C.COLORS.flame[3], alpha)
    love.graphics.polygon("fill", -8, -5, -8 - 16 * f, 0, -8, 5)
  end
  love.graphics.setColor(c[1], c[2], c[3], 0.25 * alpha)
  love.graphics.polygon("fill", 18, 0, -12, -11, -6, 0, -12, 11)
  love.graphics.setColor(c[1], c[2], c[3], alpha)
  love.graphics.setLineWidth(2)
  love.graphics.polygon("line", 18, 0, -12, -11, -6, 0, -12, 11)
  love.graphics.pop()
  love.graphics.setLineWidth(1)
end

return Player
