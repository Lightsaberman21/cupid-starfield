local C = {}

C.TITLE = "STARDRIFT"
C.W, C.H = 1280, 720

C.PHYSICS = {
  meter = 64,
  step = 1 / 120,
  max_steps = 8,
}

C.PLAYER = {
  radius = 14,
  density = 1,
  thrust = 620,
  turn_speed = 4.4,
  max_speed = 520,
  linear_damping = 0.55,
  dash_speed = 480,
  dash_cooldown = 1.6,
  max_hp = 3,
  invuln_time = 1.4,
}

C.ASTEROID = {
  min_radius = 18,
  max_radius = 46,
  max_speed = 360,
  restitution = 0.85,
}

C.PICKUP = {
  radius = 11,
  lifetime = 9,
}

C.SPAWN = {
  base = 3,
  per_level = 1.5,
  max = 16,
  interval = 1.1,
  telegraph = 1.0,
  safe_radius = 260,
}

C.LEVEL = { every = 5 }
C.COMBO = { window = 3.0, max = 8 }
C.SCORE = { pickup = 10 }

C.COLORS = {
  bg        = { 0.04, 0.05, 0.10 },
  text      = { 0.92, 0.94, 1.00 },
  dim       = { 0.55, 0.60, 0.75 },
  player    = { 0.45, 0.90, 1.00 },
  flame     = { 1.00, 0.62, 0.20 },
  asteroid  = { 0.78, 0.55, 0.95 },
  pickup    = { 1.00, 0.88, 0.35 },
  danger    = { 1.00, 0.35, 0.40 },
  wall      = { 0.25, 0.35, 0.75 },
}

return C
