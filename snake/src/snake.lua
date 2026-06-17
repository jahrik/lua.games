local cfg = require("src.config")

local Snake = {}

function Snake:load()
  local startX = math.floor(cfg.COLS / 2)
  local startY = math.floor(cfg.ROWS / 2)
  self.body         = {}
  for i = 0, cfg.START_LEN - 1 do
    self.body[i + 1] = {x = startX - i, y = startY}
  end
  self.dir          = {x = 1, y = 0}
  self.nextDir      = {x = 1, y = 0}
  self.alive        = true
  self.tickTimer    = cfg.TICK_BASE
  self.tickInterval = cfg.TICK_BASE
  self.growPending  = 0
end

function Snake:setDir(dx, dy)
  if dx == -self.dir.x and dy == -self.dir.y then return end
  self.nextDir = {x = dx, y = dy}
end

-- Returns "moved", "died", or nil (no tick yet).
function Snake:update(dt)
  if not self.alive then return nil end
  self.tickTimer = self.tickTimer - dt
  if self.tickTimer > 0 then return nil end
  self.tickTimer = self.tickTimer + self.tickInterval

  self.dir = self.nextDir
  local head    = self.body[1]
  local newHead = {x = head.x + self.dir.x, y = head.y + self.dir.y}

  if newHead.x < 1 or newHead.x > cfg.COLS or
     newHead.y < 1 or newHead.y > cfg.ROWS then
    self.alive = false
    return "died"
  end

  -- check self-collision against all segments except the tail (which will move)
  local checkLen = self.growPending > 0 and #self.body or #self.body - 1
  for i = 1, checkLen do
    local seg = self.body[i]
    if seg.x == newHead.x and seg.y == newHead.y then
      self.alive = false
      return "died"
    end
  end

  table.insert(self.body, 1, newHead)
  if self.growPending > 0 then
    self.growPending = self.growPending - 1
  else
    table.remove(self.body)
  end

  return "moved"
end

function Snake:eat()
  self.growPending = self.growPending + 1
end

function Snake:occupies(x, y)
  for _, seg in ipairs(self.body) do
    if seg.x == x and seg.y == y then return true end
  end
  return false
end

function Snake:head()
  return self.body[1]
end

function Snake:length()
  return #self.body
end

function Snake:draw()
  local cell = cfg.CELL
  local oy   = cfg.OFFSET_Y
  local n    = #self.body
  for i, seg in ipairs(self.body) do
    local px = (seg.x - 1) * cell
    local py = oy + (seg.y - 1) * cell
    if i == 1 then
      -- head: bright cyan-green with glow
      love.graphics.setColor(0, 1, 0.6, 0.18)
      love.graphics.rectangle("fill", px, py, cell, cell)
      love.graphics.setColor(0.4, 1, 0.75, 1)
      love.graphics.rectangle("fill", px + 2, py + 2, cell - 4, cell - 4)
    else
      local fade = 1 - ((i - 1) / n) * 0.55
      love.graphics.setColor(0, fade * 0.9, fade * 0.45, 1)
      love.graphics.rectangle("fill", px + 2, py + 2, cell - 4, cell - 4)
    end
  end
end

return Snake
