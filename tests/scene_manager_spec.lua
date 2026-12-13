local SceneManager = require("src.core.scene_manager")

describe("scene_manager", function()
  it("calls leave then enter with arguments", function()
    local log = {}
    local sm = SceneManager.new()
    sm:register("a", { enter = function(_, x) log[#log + 1] = "enter a " .. tostring(x) end,
                       leave = function() log[#log + 1] = "leave a" end })
    sm:register("b", { enter = function(_, x) log[#log + 1] = "enter b" .. tostring(x) end })
    sm:switch("a", 1)
    sm:switch("b", 2)
    eq(table.concat(log, ","), "enter a 1, leave a, enter b 2")
    eq(sm.name, "b")
  end)

  it("forwards events and tolerates missing handlers", function()
    local got
    local sm = SceneManager.new()
    sm:register("a", { update = function(_, dt) got = dt end })
    sm:switch("a")
    sm:forward("update", 0.5)
    sm:forward("draw")
    eq(got, 0.5)
  end)

  it("errors on unkown scenes", function()
    local ok = pcall(function() SceneManager.new():switch("nope") end)
    eq(ok, false)
  end)
end)
