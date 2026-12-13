local debug_build = os.getenv("STARDRIFT_DEBUG") == "1"
for _, a in ipairs(arg or {}) do
  if a == "--debug" then debug_build = true end
end

if debug_build then
  require("lib.cupid.cupid")
end

function love.conf(t)
  t.identity = "stardrift"
  t.console = false

  t.window.title = "Stardrift" .. (debug_build and "  [debug]" or "")
  t.window.width = 1280
  t.window.height = 720
  t.window.resizeable = false
  t.window.vsync = 1
  t.window.msaa = 4

  t.modules.touch = false
  t.modules.video = false
end
