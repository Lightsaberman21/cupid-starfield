local save = require("src.core.save")

describe("save", function()
  it("round-trips numbers and strings", function()
    local t = save.decode(save.encode({ best = 1200, name = "ace" })
    eq(t.best, 1200)
    eq(t.name, "ace")
  end)

  it("encodes keys in a stable order", function()
    eq(save.encode({ b = 2, a = 1 }), "a=1\nb=2\n")
  end)

  it("ignores malformed lines and nil input", function()
    eq(next(save.decode("garbage\n=oops\n")), nil)
    eq(next(save.decode(nil)), nil)
  end)
end)
