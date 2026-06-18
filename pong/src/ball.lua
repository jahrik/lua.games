local cfg            = require("src.config")
local checkCollision = require("src.collision")
Ball = {}

function Ball:load(sw, sh)
  self.width    = cfg.BALL_SIZE
  self.height   = cfg.BALL_SIZE
  self.hitCount = 0
  self.trail    = {}
  self:reset(1, sw, sh)
end

function Ball:reset(direction, sw, sh)
  self.x        = sw / 2 - self.width  / 2
  self.y        = sh / 2 - self.height / 2
  self.speed    = cfg.BASE_SPEED
  self.xVel     = self.speed * (direction or 1)
  self.yVel     = love.math.random(50, 110) * (love.math.random(2) == 1 and -1 or 1)
  self.hitCount = 0
  self.trail    = {}
end

function Ball:update(dt, sw, sh, player, ai)
  table.insert(self.trail, 1, {x = self.x, y = self.y})
  if #self.trail > 10 then table.remove(self.trail) end

  local speed = math.sqrt(self.xVel * self.xVel + self.yVel * self.yVel)
  local steps = math.max(1, math.ceil(speed * dt / self.width))
  local subdt = dt / steps
  local event
  for _ = 1, steps do
    self:move(subdt)
    event = self:collide(sw, sh, player, ai)
    if event then break end
  end
  return event
end

function Ball:draw()
  for idx, pos in ipairs(self.trail) do
    local alpha = (1 - idx / #self.trail) * 0.35
    love.graphics.setColor(0, 0.85, 1, alpha)
    love.graphics.rectangle("fill", pos.x, pos.y, self.width, self.height)
  end
  love.graphics.setColor(0, 0.85, 1, 0.12)
  love.graphics.rectangle("fill", self.x - 7, self.y - 7, self.width + 14, self.height + 14)
  love.graphics.setColor(0, 0.85, 1, 0.28)
  love.graphics.rectangle("fill", self.x - 3, self.y - 3, self.width + 6,  self.height + 6)
  love.graphics.setColor(0, 0.92, 1, 1)
  love.graphics.rectangle("fill", self.x, self.y, self.width, self.height)
  love.graphics.setColor(1, 1, 1, 1)
end

function Ball:move(dt)
  self.x = self.x + self.xVel * dt
  self.y = self.y + self.yVel * dt
end

function Ball:collide(sw, sh, player, ai)
  if checkCollision(self, player) and self.xVel < 0 then
    self.x        = player.x + player.width
    self.hitCount = self.hitCount + 1
    self.speed    = math.min(cfg.BASE_SPEED + self.hitCount * cfg.SPEED_INCREMENT, cfg.MAX_SPEED)
    self.xVel     = self.speed
    self.yVel     = ((self.y + self.height / 2) - (player.y + player.height / 2)) * 5
    return "hit_paddle"
  end

  if checkCollision(self, ai) and self.xVel > 0 then
    self.x        = ai.x - self.width
    self.hitCount = self.hitCount + 1
    self.speed    = math.min(cfg.BASE_SPEED + self.hitCount * cfg.SPEED_INCREMENT, cfg.MAX_SPEED)
    self.xVel     = -self.speed
    self.yVel     = ((self.y + self.height / 2) - (ai.y + ai.height / 2)) * 5
    return "hit_paddle"
  end

  if self.y < 0 then
    self.y    = 0
    self.yVel = math.abs(self.yVel)
    return "hit_wall"
  end
  if self.y + self.height > sh then
    self.y    = sh - self.height
    self.yVel = -math.abs(self.yVel)
    return "hit_wall"
  end

  if self.x + self.width < 0 then return "scored_ai"    end
  if self.x > sw             then return "scored_player" end
end
