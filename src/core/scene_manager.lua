local SceneManager = {}
SceneManager.__index = SceneManager

function SceneManager.new()
  return setmetatable({ scenes = {}, current = nil, name = nil }, SceneManager)
end

function SceneManager:register(name, scene)
  self.scenes[name] = scene
  return self
end

function SceneManager:switch(name, ...)
  local nxt = self.scenes[name]
  if not nxt then error("unkown scene: " .. tostring(name), 2) end
  if self.current and self.current.leave then self.current:leave() end
  self.current, self.name = nxt, name
  if nxt.enter then nxt:enter(...) end
end

function SceneManager:forward(event, ...)
  local s = self.current
  if s and s[event] then return s[event](s, ...) end
end

return SceneManager
