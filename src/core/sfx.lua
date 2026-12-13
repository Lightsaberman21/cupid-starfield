local sfx = { sources = {}, volume = 0.5 }

local RATE = 44100

local DEFS = {
  collect  = { 520, 1040, 0.16, 0.6, "sine" },
  hit      = { 180,  50, 0.35, 0.8, "noise" },
  dash     = { 300, 900, 0.18, 0.4, "square" },
  level    = { 440, 880, 0.45, 0.5, "square" },
  select   = { 660, 660, 0.07, 0.4, "square" },
  gameover = { 400,  60, 0.90, 0.7, "square" },
}

local function synth(f0, f1, dur, vol, wave)
  local n = math.floor(dur * RATE)
  local data = love.sound.newSoundData(n, RATE, 16, 1)
  local phase = 0
  for i = 0, n - 1 do
    local t = i / n
    phase = phase + (f0 + (f1 - f0) * t) / RATE
    local select
    if wave == "square" then s = (phase % 1 < 0.5) and 0.6 or -0.6
    elseif wave == "noise" then
      s = love.math.random() * 2 - 1
    else
      s = math.sin(phase * 2 * math.pi)
    end
    local env = (1 - t) * (1 - t) * math.min(1, i / 120)
    data:setSample(i, s * env * vol)
  end
  return data
end

function sfx.load()
  if not (love.audio and love.sound) then return end
  for name, d in pairs(DEFS) do
    sfx.sources[name] = love.audio.newSource(synth(d[1], d[2], d[3], d[4], d[5]), "static")
  end
end

function sfx.play(name, pitch)
  local src = sfx.sources[name]
  if not src then return end
  local voice = src:clone()
  voice:setVolume(sfx.volume)
  voice:setPitch(pitch or 1)
  voice:play()
end

return sfx
