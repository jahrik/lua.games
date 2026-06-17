local cfg = require("src.config")

local Food = {x = 1, y = 1}

function Food:spawn(snake)
  local tries = 0
  repeat
    self.x = love.math.random(1, cfg.COLS)
    self.y = love.math.random(1, cfg.ROWS)
    tries  = tries + 1
  until not snake:occupies(self.x, self.y) or tries > cfg.COLS * cfg.ROWS
end

function Food:draw()
  local px    = (self.x - 1) * cfg.CELL
  local py    = cfg.OFFSET_Y + (self.y - 1) * cfg.CELL
  local pulse = 0.65 + 0.35 * math.sin(love.timer.getTime() * 5)
  love.graphics.setColor(1, pulse * 0.35, 0, 0.22)
  love.graphics.rectangle("fill", px, py, cfg.CELL, cfg.CELL)
  love.graphics.setColor(1, 0.55, 0, 1)
  love.graphics.rectangle("fill", px + 3, py + 3, cfg.CELL - 6, cfg.CELL - 6)
  love.graphics.setColor(1, 0.9, 0.4, 0.8)
  love.graphics.rectangle("fill", px + 6, py + 6, cfg.CELL - 12, cfg.CELL - 12)
end

return Food
