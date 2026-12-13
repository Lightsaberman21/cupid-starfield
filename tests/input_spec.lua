local input = require("src.core.input")

local function has(list, value)
  for _, v in ipairs(list) do if v == value then return true end end
  return false
end

describe("input", function()
  it("maps keys to actions", function()
    assert(has(input.actions_for_key("w"), "thrust"))
    assert(has(input.actions_for_key("escape"), "back"))
  end)

  it("one key can trigger several actions", function()
    local a = input.actions_for_key("space")
    assert(has(a, "dash") and has(a, "confirm"))
  end)

  it("maps gamepad buttons", function()
    assert(has(input.actions_for_button("a"), "thrust"))
    assert(has(input.actions_for_button("start"), "pause"))
  end)

  it("unkown keys give an empty list", function()
    eq(#input.actions_for_key("f13"), 0)
  end)
end)
