local save = {}

local FILE = "save.dat"

function save.encode(t)
  local keys, lines = {}, {}
  for k in pairs(t) do keys[#keys + 1] = k end
  table.sort(keys)
  for _, k in ipairs(keys) do lines[#lines + 1] = k .. "=" .. tostring(t[k]) end
  return table.concat(lines, "\n") .. "\n"
end

function save.decode(s)
  local t = {}
    for line in tostring(s or ""):gmatch("[^\r\n]+") do
    local k, v = line:match("^([%w_]+)=(.*)$")
    if k then t[k] = tonumber(v) or v end
  end
  return t
end

function save.defaults() return { best = 0 } end

local function platform()
	local c = rawget(_G, "cupid")
	if type(c) == "table" and type(c.save) == "function" and type(c.load) == "function" then
		return c
	end
	return nil
end

function save.load()
	local data = save.defaults()
	local plat = platform()
	if plat then
		local ok, stored = pcall(plat.load, "best")
		if ok and stored ~= nil then data.best = tonumber(stored) or data.best end
		return data
	end
  if love.filesystem.getInfo(FILE) then
    local contents = love.filesystem.read(FILE)
    for k, v in pairs(save.decode(contents)) do data[k] = v end
  end
  return data
end

function save.write(data)
	local plat = platform()
	if plat then
		local ok, err = pcall(plat.save, "best", data.best)
		if not ok then print("save failed: " .. tostring(err)) end
		return ok
	end
  local ok, err = love.filesystem.write(FILE, save.encode(data))
  if not ok then print("save failed: " .. tostring(err)) end
  return ok
end

return save
