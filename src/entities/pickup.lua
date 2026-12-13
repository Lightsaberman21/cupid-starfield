local C = require("src.constants")

local K = C.PICKUP
local Pickup = {}
Pickup.__index = Pickup
function Pickup.new(world, x, y)
  local self = setmetatable({}, Pickup)
  self.body = love.physics.newBody(world, x, y, "static")
  self.shape = love.physics.newCircleShape(self.body, K.radius)
  self.shape:setSensor(true)
  self.body:setUserData({ kind = "pickup", ref = self })
  self.life = K.lifetime
  self.age = 0
  self.collected = false
  return self
end

function Pickup:update(dt)
  self.age = self.age + dt
  self.life = self.life - dt
end

function Pickup:expired() return self.life <= 0 end

function Pickup:destroy()
  if not self.body:isDestroyed() then self.body:destroy() end
end

function Pickup:draw()
  local x, y = self.body:getPosition()

  local c = C.COLORS.pickup
  local fade = self.life < 2.5 and (0.5 + 0.5 * math.sin(self.age * 16)) or 1
  local pulse = 1 + 0.12 * math.sin(self.age * 5)

  love.graphics.setColor(c[1], c[2], c[3], 0.12 * fade)
  love.graphics.circle("fill", x, y, K.radius * 2.6 * pulse)
  love.graphics.setColor(c[1], c[2], c[3], 0.5 * fade)
  love.graphics.arc("line", "open", x, y, K.radius * 2, -math.pi / 2,
    -math.pi / 2 + (self.life / K.lifetime) * math.pi * 2)

  love.graphics.push()
  love.graphics.translate(x, y)
  love.graphics.rotate(self.age * 1.8)
  love.graphics.setColor(c[1], c[2], c[3], fade)
  local r = K.radius * pulse
  love.graphics.setLineWidth(2)
  love.graphics.polygon("line", 0, -r, r * 0.7, 0, 0, r, -r * 0.7, 0)
  love.graphics.pop()
  love.graphics.setLineWidth(1)
end

return Pickup
