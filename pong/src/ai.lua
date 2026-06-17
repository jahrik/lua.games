local cfg  = require("src.config")
Ai = {}

local offset       = 0
local prevBallXVel = 0

local function predictY(ball, ai_x, sh)
  if ball.xVel <= 0 then return nil end
  local eta    = (ai_x - ball.x) / ball.xVel
  local pred_y = ball.y + ball.yVel * eta
  local max_y  = sh - ball.height
  local period = 2 * max_y
  pred_y = pred_y % period
  if pred_y > max_y then pred_y = period - pred_y end
  return pred_y + ball.height / 2
end

function Ai:load(sw, sh)
  self.width   = cfg.PADDLE_WIDTH
  self.height  = cfg.PADDLE_HEIGHT
  self.x       = sw - self.width - cfg.PADDLE_MARGIN
  self.y       = sh / 2 - self.height / 2
  self.yVel    = 0
  self.speed   = cfg.PADDLE_SPEED
  offset       = 0
  prevBallXVel = 0
end

function Ai:update(dt, ball, sh)
  if ball.xVel > 0 and prevBallXVel <= 0 then
    offset = love.math.random(-cfg.AI_IMPERFECTION, cfg.AI_IMPERFECTION)
  end
  prevBallXVel = ball.xVel

  local pred   = predictY(ball, self.x, sh)
  local target = pred and (pred + offset) or (self.y + self.height / 2)
  local center = self.y + self.height / 2

  if center > target + cfg.AI_DEAD_ZONE then
    self.yVel = -self.speed
  elseif center < target - cfg.AI_DEAD_ZONE then
    self.yVel = self.speed
  else
    self.yVel = 0
  end

  self.y = self.y + self.yVel * dt
  if self.y < 0 then self.y = 0 end
  if self.y + self.height > sh then self.y = sh - self.height end
end

function Ai:draw()
  love.graphics.setColor(1, 0.25, 0.55, 0.18)
  love.graphics.rectangle("fill", self.x - 5, self.y - 5, self.width + 10, self.height + 10)
  love.graphics.setColor(1, 0.35, 0.65, 1)
  love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
  love.graphics.setColor(1, 1, 1, 1)
end

-- exposed for testing
Ai._predictY = predictY
