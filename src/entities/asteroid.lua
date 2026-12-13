local C = require("src.constants")
local util = require("src.core.util")

local A = C.ASTEROID
local Asteroid = {}
Asteroid.__index = Asteroid

local VERTS = 7

function Asteroid.new(world, x, y, radius, vx, vy)
  local self = setmetatable({}, Asteroid)
  local pts = {}
  for i = 0, VERTS -1 do
    local ang = (i / VERTS) * math.pi * 2
    local r = radius * util.rand(0.8, 1.0)
    pts[#pts + 1] = math.cos(ang) * r
    pts[#pts + 1] = math.sin(ang) * r
  end
  self.radius = radius
  self.body = love.physics.newBody(world, x, y, "dynamic")
  self.shape = love.physics.newPolygonShape(self.body, unpack(pts))
  self.shape:setRestitution(A.restitution)
  self.shape:setFriction(0)
  self.body:setLinearVelocity(vx, vy)
  self.body:setAngularVelocity(util.rand(-1.5, 1.5))
  self.body:setUserData({ kind = "asteroid", ref = self })
  return self
end

function Asteroid:destroy()
  if not self.body:isDestroyed() then self.body:destroy() end
end

function Asteroid:draw()
	local pts = { self.body:getWorldPoints(self.shape:getPoints()) }
	local c = C.COLORS.asteroid
  love.graphics.setColor(c[1], c[2], c[3], 0.14)
  love.graphics.polygon("fill", pts)
  love.graphics.setColor(c[1], c[2], c[3], 0.95)
  love.graphics.setLineWidth(2)
  love.graphics.polygon("line", pts)
  love.graphics.setLineWidth(1)
end

return Asteroid
