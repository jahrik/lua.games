local cfg  = require("src.config")
Player = {}

function Player:load(sw, sh)
  self.x      = cfg.PADDLE_MARGIN
  self.y      = sh / 2 - cfg.PADDLE_HEIGHT / 2
  self.width  = cfg.PADDLE_WIDTH
  self.height = cfg.PADDLE_HEIGHT
  self.speed  = cfg.PADDLE_SPEED
end

function Player:update(dt, sh)
  self:move(dt)
  self:clamp(sh)
end

function Player:draw()
  love.graphics.setColor(0, 0.75, 1, 0.18)
  love.graphics.rectangle("fill", self.x - 5, self.y - 5, self.width + 10, self.height + 10)
  love.graphics.setColor(0, 0.88, 1, 1)
  love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
  love.graphics.setColor(1, 1, 1, 1)
end

function Player:move(dt)
  if love.keyboard.isDown("w") then
    self.y = self.y - self.speed * dt
  elseif love.keyboard.isDown("s") then
    self.y = self.y + self.speed * dt
  end
end

function Player:clamp(sh)
  if self.y < 0 then self.y = 0 end
  if self.y + self.height > sh then self.y = sh - self.height end
end
