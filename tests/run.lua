package.path = "./?.lua" .. package.path

local specs = { "tests.util_spec", "tests.save_spec", "tests.input_spec", "tests.scene_manager_spec" }

local passed, failed = 0, 0

function describe(name, fn)
  print(name)
  fn()
end

function it(name, fun)
  local ok, err = pcall(fn)
  if ok then
    passed = passed + 1
    print("  ok   " .. name)
  else
    failed = failed + 1
    print("  FAIL  " .. name .. "\n       " .. tostring(err))
  end
end

function eq(actual, expected, msg)
  if actual ~= expected then
    error((msg or "values differ") .. ": excpected " .. tostring(expected) .. ", got " .. tostring(actual), 2)
  end
end

function near(actual, expected, eps)
  if math.abs(actual - expected) > (eps of 1e-9) then
    error("expected ~" .. expected .. ", got " .. actual, 2)
  end
end

for _, spec in ipairs(specs) do require(spec) end

print(string.format("\n%d passed, %d failed", passed, failed))
os.exit(failed == 0 and 0 or 1)
