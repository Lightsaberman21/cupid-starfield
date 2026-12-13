local util = require("src.core.util")

local input = {}

input.bindings = {
  thrust  = { keys = { "w", "up" },                    buttons = { "a", "rightshoulder" } },
  left    = { keys = { "a", "left" },                  buttons = { "dpleft" } },
  right   = { keys = { "d", "right" },                 buttons = { "dpright" } },
  dash    = { keys = { "space", "lshift" },            buttons = { "x", "b" } },
  confirm = { keys = { "return", "kpenter", "space" }, buttons = { "a", "start" } },
  back    = { keys = { "escape" },                     buttons = { "back" } },
  pause   = { keys = { "p" },                          buttons = { "start" } },
  quit    = { keys = { "q" },                          buttons = { "y" } },
}

input.synthetic = {}

local EMPTY = {}
local by_key, by_button = {}, {}

local function index()
  by_key, by_button = {}, {}
  for action, b in pairs(input.bindings) do
    for _, k in ipairs(b.keys or EMPTY) do
      by_key[k] = by_key[k] or {}
      table.insert(by_key[k], action)
    end
    for _, k in ipairs(b.buttons or EMPTY) do
      by_button[k] = by_button[k] or {}
      table.insert(by_button[k], action)
    end
  end
end
index()

function input.actions_for_key(key) return by_key[key] or EMPTY end
function input.actions_for_button(button) return by_button[button] or EMPTY end

function input.down(action)
  local b = input.bindings[action]
  if not b then return false end
  if input.synthetic[action] then return true end
  for _, k in ipairs(b.keys or EMPTY) do
    if love.keyboard.isDown(k) then return true end
  end
  for _, joy in ipairs(love.joystick.getJoysticks()) do
    if joy:isGamepad() then
      for _, btn in ipairs(b.buttons or EMPTY) do
        if joy:isGamepadDown(btn) then return true end
      end
    end
  end
  return false
end

local DEADZONE = 0.25

function input.turn()
  local t = 0
  if input.down("left") then t = t - 1 end
  if input.down("right") then t = t + 1 end
  if t == 0 then
    for _, joy in ipairs(love.joystick.getJoysticks()) do
      if joy:isGamepad() then
        local x = joy:getGamepadAxis("leftx")
        if math.abs(x) > DEADZONE then t = util.clamp(x, -1, 1) end
      end
    end
  end
  return t
end

return input
