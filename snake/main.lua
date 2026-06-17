local cfg     = require("src.config")
local Snake   = require("src.snake")
local Food    = require("src.food")
local Sounds  = require("src.sounds")
local Effects = require("src.effects")

local sw, sh
local score, highScore, level
local state = "menu"
local fonts = {}
local deadTimer = 0

local function computeInterval(lvl)
  return math.max(cfg.TICK_MIN, cfg.TICK_BASE * (cfg.TICK_DECAY ^ lvl))
end

local function startGame()
  Snake:load()
  Food:spawn(Snake)
  score      = 0
  level      = 0
  Snake.tickInterval = computeInterval(0)
  state      = "playing"
end

function love.load()
  sw = love.graphics.getWidth()
  sh = love.graphics.getHeight()

  fonts.title   = love.graphics.newFont(80)
  fonts.score   = love.graphics.newFont(28)
  fonts.message = love.graphics.newFont(26)
  fonts.sub     = love.graphics.newFont(17)
  fonts.level   = love.graphics.newFont(20)

  highScore = 0
  score     = 0
  level     = 0
  Sounds:load()
  Effects:load()
end

function love.keypressed(key)
  if key == "escape" then love.event.quit() end

  if state == "menu" or state == "dead" then
    if key == "space" or key == "return" then startGame() end
    return
  end

  if state == "playing" then
    if     key == "w" or key == "up"    then Snake:setDir( 0, -1)
    elseif key == "s" or key == "down"  then Snake:setDir( 0,  1)
    elseif key == "a" or key == "left"  then Snake:setDir(-1,  0)
    elseif key == "d" or key == "right" then Snake:setDir( 1,  0)
    end
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  Effects:update(dt)

  if state ~= "playing" then
    if state == "dead" then
      deadTimer = deadTimer - dt
    end
    return
  end

  local event = Snake:update(dt)

  if event == "moved" then
    local head = Snake:head()
    if head.x == Food.x and head.y == Food.y then
      Snake:eat()
      score = score + 1
      if score > highScore then highScore = score end

      local newLevel = math.floor(score / cfg.SPEED_UP)
      if newLevel > level then
        level = newLevel
        Snake.tickInterval = computeInterval(level)
        Sounds:play("speedup")
        Effects:flash(0.3, 0.8, 1)
      else
        Sounds:play("eat")
      end

      local px = (Food.x - 1) * cfg.CELL + cfg.CELL / 2
      local py = cfg.OFFSET_Y + (Food.y - 1) * cfg.CELL + cfg.CELL / 2
      Effects:spawnSparks(px, py, 1, 0.6, 0)
      Food:spawn(Snake)
    end

  elseif event == "died" then
    Sounds:play("die")
    Effects:flash(1, 0.1, 0.1)
    local head = Snake:head()
    local px   = (head.x - 1) * cfg.CELL + cfg.CELL / 2
    local py   = cfg.OFFSET_Y + (head.y - 1) * cfg.CELL + cfg.CELL / 2
    Effects:spawnSparks(px, py, 1, 0.2, 0.2)
    state     = "dead"
    deadTimer = 0.6
  end
end

function love.draw()
  -- background
  love.graphics.setColor(0.04, 0.04, 0.09, 1)
  love.graphics.rectangle("fill", 0, 0, sw, sh)

  -- header bar
  love.graphics.setColor(0.08, 0.08, 0.14, 1)
  love.graphics.rectangle("fill", 0, 0, sw, cfg.OFFSET_Y)

  -- grid border
  love.graphics.setColor(0.18, 0.18, 0.28, 1)
  love.graphics.rectangle("line", 0, cfg.OFFSET_Y, sw, sh - cfg.OFFSET_Y)

  -- subtle grid lines
  love.graphics.setColor(0.09, 0.09, 0.14, 1)
  for col = 1, cfg.COLS - 1 do
    love.graphics.rectangle("fill", col * cfg.CELL - 1, cfg.OFFSET_Y, 1, sh - cfg.OFFSET_Y)
  end
  for row = 1, cfg.ROWS - 1 do
    love.graphics.rectangle("fill", 0, cfg.OFFSET_Y + row * cfg.CELL - 1, sw, 1)
  end

  -- header: score and level
  love.graphics.setFont(fonts.score)
  love.graphics.setColor(0.4, 1, 0.6, 0.9)
  love.graphics.printf("SCORE  " .. score, 0, 16, sw / 2, "center")
  love.graphics.setColor(0.6, 0.6, 0.8, 0.7)
  love.graphics.printf("BEST  " .. highScore, sw / 2, 16, sw / 2, "center")

  if level > 0 then
    love.graphics.setFont(fonts.level)
    love.graphics.setColor(0.3, 0.8, 1, 0.7)
    love.graphics.printf("LVL " .. level, sw - 120, 4, 110, "right")
  end

  Effects:draw()

  if state == "playing" or state == "dead" then
    Food:draw()
    Snake:draw()
  end

  if state == "menu" then
    love.graphics.setFont(fonts.title)
    love.graphics.setColor(0.4, 1, 0.6, 0.92)
    love.graphics.printf("SNAKE", 0, sh / 2 - 80, sw, "center")
    love.graphics.setFont(fonts.message)
    love.graphics.setColor(1, 1, 1, 0.65)
    love.graphics.printf("PRESS SPACE TO START", 0, sh / 2 + 20, sw, "center")
    love.graphics.setFont(fonts.sub)
    love.graphics.setColor(0.7, 0.7, 0.8, 0.5)
    love.graphics.printf("WASD or Arrow Keys to move", 0, sh / 2 + 58, sw, "center")
    love.graphics.printf("Eat food to grow  ·  Don't hit the walls or yourself", 0, sh / 2 + 82, sw, "center")
  end

  if state == "dead" and deadTimer <= 0 then
    love.graphics.setFont(fonts.title)
    love.graphics.setColor(1, 0.25, 0.3, 1)
    love.graphics.printf("GAME OVER", 0, sh / 2 - 80, sw, "center")
    love.graphics.setFont(fonts.message)
    love.graphics.setColor(1, 1, 1, 0.65)
    love.graphics.printf("Score: " .. score, 0, sh / 2 + 10, sw, "center")
    love.graphics.setFont(fonts.sub)
    love.graphics.setColor(0.7, 0.7, 0.8, 0.5)
    love.graphics.printf("PRESS SPACE TO PLAY AGAIN", 0, sh / 2 + 50, sw, "center")
  end

  love.graphics.setColor(1, 1, 1, 1)
end
