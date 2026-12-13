local App = require("src.app")

function love.load() App.load() end
function love.update(dt) App.update(dt) end
function love.draw() App.draw() end
function love.keypressed(key) App.keypressed(key) end
function love.gamepadpressed(joy, button) App.gamepadpressed(joy, button) end
function love.focus(f) App.focus(f) end
