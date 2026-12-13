local util = {}

local function rnd()
  if love and love.math then return love.math.random() end
  return math.random()
end

function util.clamp(v, lo, hi)
  if v < lo then return lo end
  if v > hi then return hi end
  return v
end

function util.lerp(a, b, t) return a + (b - a) * t end

function util.sign(v)
  if v > 0 then return 1 elseif v < 0 then return -1 end
  return 0
end

function util.approach(v, target, delta)
  if v < target then return math.min(v + delta, target) end
  return math.max(v - delta, target)
end

function util.wrap_angle(a)
  local two_pi = math.pi * 2
  a = a % two_pi
  if a > math.pi then a = a - two_pi end
  return a
end

function util.dist(x1, y1, x2, y2)
  local dx, dy = x2 - x1, y2 - y1
  return math.sqrt(dx * dx + dy * dy)
end

function util.rand(lo, hi) return lo + rnd() * (hi - lo) end

function util.out_cubic(t)
  t = 1 - util.clamp(t, 0, 1)
  return 1 - t * t * t
end

function util.format_score(n) return string.format("%06d", math.floor(n)) end

return util
