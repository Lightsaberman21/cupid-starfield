local util = require("src.core.util")

local fx = { particles = {}, shake = 0}

local MAX_PARTICLES = 1200

function fx.reset()
  fx.particles = {}
  fx.shake = 0
end

function fx.emit(x, y, vx, vy, life, size, color)
  if #fx.particles >= MAX_PARTICLES then return end
  fx.particles[#fx.particles + 1] = {
    x = x, y = y, vx = vx, vy = vy, life = life, max = life, size = size, color = color,
  }
end

function fx.burst(x, y, n, color, speed, life, size)
  for _ = 1, n do
    local a = util.rand(0, math.pi * 2)
    local s = util.rand(speed * 0.3, speed)
    fx.emit(x, y, math.cos(a) * s, math.sin(a) * s,
      util.rand(life * 0.5, life), util.rand(size * 0.6, size), color)
  end
end

function fx.add_shake(amount) fx.shake = math.min(fx.shake + amount, 22) end

function fx.update(dt)
  fx.shake = util.approach(fx.shake, 0, dt * 40)
  local ps = fx.particles
  for i = #ps, 1, -1 do
    local p = ps[i]
    p.life = p.life -dt
    if p.life <= 0 then
      ps[i] = ps[#ps]
      ps[#ps] = nil
    else
      p.x = p.x + p.vx * dt
      p.y = p.y + p.vy * dt
      p.vx = p.vx * (1 - 1.5 * dt)
      p.vy = p.vy * (1 - 1.5 * dt)
    end
  end
end

function fx.offset()
	if fx.shake <= 0.01 then return 0, 0 end
	return util.rand(-fx.shake, fx.shake), util.rand(-fx.shake, fx.shake)
end

function fx.draw()
	for _, p in ipairs(fx.particles) do
		local k = p.life / p.max
		love.graphics.setColor(p.color[1], p.color[2], p.color[3], k)
		love.graphics.circle("fill", p.x, p.y, p.size * (0.3 + 0.7 * k))
	end
end

return fx
