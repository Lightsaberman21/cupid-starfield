local fonts = { cache = {} }

function fonts.get(size)
  local f = fonts.cache[size]
  if not f then
    f = love.graphics.newFont(size)
    fonts.cache[size] = f
  end
  return f
end

return fonts
