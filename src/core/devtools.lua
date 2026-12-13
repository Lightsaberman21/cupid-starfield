local devtools = { enabled = false }

function devtools.install(app)
  local cupid = rawget(_G, "cupid")
  devtools.enabled = cupid ~= nil
  if not cupid then return end

  local function play()
    local s = app.scenes.current
    return s and s.dev_stats and s or nil
  end

  cupid.add("help", function()
    return "god() spawn(n) pickup() score(n) scene(name) physics() stats() | [ ] time | F3 physics"

  end)
  cupid.add("god", function()
    local p = play()
    if not p then return "not in a run" end
    p.player.god = not p.player.god
    return "god mode " .. (p.player.god and "ON" or "OFF")
  end)
  cupid.add("spawn", function(n)
    local p = play()
    if not p then return "not in a run" end
    p:dev_spawn(n or 1)
    return "queued " .. (n or 1) .. " asteroid(s)"
  end)
  cupid.add("pickup", function()
    local p = play()
    if not p then return "not in a run" end
    p:dev_pickup()
      return "pickup respawned"
  end)
  cupid.add("score", function(n)
    local p = play()
    if not p then return "not in a run" end
    p.score = n or p.score
    return "score = " .. p.score
  end)
  cupid.add("scene", function(name)
    if not name then return "current: " .. tostring(app.scenes.name) end
    app.scenes:switch(name)
    return "-> " .. name
  end)
  cupid.add("physics", function()
    cupid.config.physics_show = not cupid.config.physics_show
    return "physics overlay " .. (cupid.config.physics_show and "ON" or "OFF")
  end)
  cupid.add("stats", function()
    local p = play()
    return p and p:dev_stats() or ("fps " .. love.timer.getFPS())
  end)
end

function devtools.keypressed(key)
  if not devtools.enabled then return false end
  if key == "f3" then
    local c = rawget(_G, "cupid").config
    c.physics_show = not c.physics_show
    return true
  end
  return false
end

return devtools
