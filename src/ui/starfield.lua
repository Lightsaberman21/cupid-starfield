local C = require("src.constants")

local Starfield = {}
Starfield.__index = Starfield

function Starfield.new(count, seed)
  local rng = love.math.newRandomGenerator(seed or 1)
  local stars = {}
  for i =1, count or 160 do
    stars[i] = {
      x = rng:random() * C.W,
      y = rng:random() * C.H,
      depth = 0.2 + rng:random() * 0.8,
      phase = rng:random() * math.pi * 2,
    }
  end
  return setmetatable({ stars = stars, t = 0 }, Starfield)
end

function Starfield:update(dt) self.t = self.t + dt end

function Starfield:draw(fx, fy)
  local ox = fx and (fx - C.W / 2) or 0
  local oy = fy and (fy - C.H / 2) or 0
  for _, s in ipairs(self.stars) do
    local a = 0.25 + 0.45 * s.depth + 0.2 * math.sin(self.t * 1.5 + s.phase)
    love.graphics.setColor(0.7, 0.8, 1, a)
    local px = s.x - ox * 0.04 * s.depth
    local py = s.y - oy * 0.04 * s.depth
    love.graphics.circle("fill", px, py, 0.6 + s.depth * 1.1)
  end
end

return Starfield
