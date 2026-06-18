require("src.player")
require("src.ball")
require("src.ai")
local cfg     = require("src.config")
local Sounds  = require("src.sounds")
local Effects = require("src.effects")

local sw, sh
local scorePlayer, scoreAi = 0, 0
local state      = "serve"
local pointTimer = 0
local serveDir   = 1
local fonts      = {}

function love.load()
  sw = love.graphics.getWidth()
  sh = love.graphics.getHeight()

  fonts.title   = love.graphics.newFont(80)
  fonts.score   = love.graphics.newFont(64)
  fonts.message = love.graphics.newFont(26)
  fonts.sub     = love.graphics.newFont(17)

  Player:load(sw, sh)
  Ball:load(sw, sh)
  Ai:load(sw, sh)
  Sounds:load()
  Effects:load()
end

function love.keypressed(key)
  if key == "escape" then love.event.quit() end
  if key == "space" then
    if state == "serve" then
      state = "playing"
      Ball:reset(serveDir, sw, sh)
    elseif state == "gameover" then
      scorePlayer, scoreAi = 0, 0
      serveDir = 1
      Player:load(sw, sh)
      Ai:load(sw, sh)
      Ball:load(sw, sh)
      state = "serve"
    end
  end
end

function love.update(dt)
  dt = math.min(dt, 0.05)
  Effects:update(dt)

  if state == "serve" or state == "gameover" then return end

  if state == "point" then
    pointTimer = pointTimer - dt
    if pointTimer <= 0 then
      state = (scorePlayer >= cfg.WIN_SCORE or scoreAi >= cfg.WIN_SCORE) and "gameover" or "serve"
    end
    return
  end

  Player:update(dt, sh)
  Ai:update(dt, Ball, sh)

  local event = Ball:update(dt, sw, sh, Player, Ai)

  if event == "hit_paddle" then
    Sounds:play("hit")
    local sparkX = Ball.xVel > 0 and Ball.x or Ball.x + Ball.width
    Effects:spawnSparks(sparkX, Ball.y + Ball.height / 2, 0, 0.9, 1)
  elseif event == "hit_wall" then
    Sounds:play("wall")
  elseif event == "scored_player" then
    scorePlayer = scorePlayer + 1
    Sounds:play("score")
    Effects:flash(0, 1, 0.3)
    Effects:spawnSparks(sw - 60, sh / 2, 0, 1, 0.3)
    state = "point"; pointTimer = cfg.POINT_DELAY; serveDir = -1
  elseif event == "scored_ai" then
    scoreAi = scoreAi + 1
    Sounds:play("score")
    Effects:flash(1, 0.2, 0.2)
    Effects:spawnSparks(60, sh / 2, 1, 0.2, 0.2)
    state = "point"; pointTimer = cfg.POINT_DELAY; serveDir = 1
  end
end

function love.draw()
  love.graphics.setColor(0.04, 0.04, 0.09, 1)
  love.graphics.rectangle("fill", 0, 0, sw, sh)

  love.graphics.setColor(0.22, 0.22, 0.32, 1)
  for lineY = 0, sh, 26 do
    love.graphics.rectangle("fill", sw / 2 - 1, lineY, 2, 15)
  end

  love.graphics.setFont(fonts.score)
  love.graphics.setColor(1, 1, 1, 0.82)
  love.graphics.printf(scorePlayer, 0,         28, sw / 2 - 70, "right")
  love.graphics.printf(scoreAi,     sw/2 + 70, 28, sw / 2 - 70, "left")

  Effects:draw()

  if state ~= "gameover" then
    Player:draw()
    Ai:draw()
  end
  if state == "playing" then
    Ball:draw()
  end

  if state == "serve" then
    love.graphics.setFont(fonts.title)
    love.graphics.setColor(0, 0.9, 1, 0.92)
    love.graphics.printf("PONG", 0, sh / 2 - 90, sw, "center")
    love.graphics.setFont(fonts.message)
    love.graphics.setColor(1, 1, 1, 0.6)
    love.graphics.printf("PRESS SPACE TO SERVE", 0, sh / 2 + 10, sw, "center")
    love.graphics.setFont(fonts.sub)
    love.graphics.setColor(0.7, 0.7, 0.8, 0.5)
    love.graphics.printf("W / S  to move your paddle", 0, sh / 2 + 48, sw, "center")
    love.graphics.printf("First to " .. cfg.WIN_SCORE .. " wins", 0, sh / 2 + 72, sw, "center")
  end

  if state == "gameover" then
    love.graphics.setFont(fonts.title)
    if scorePlayer >= cfg.WIN_SCORE then
      love.graphics.setColor(0.15, 1, 0.45, 1)
      love.graphics.printf("YOU WIN!", 0, sh / 2 - 70, sw, "center")
    else
      love.graphics.setColor(1, 0.25, 0.35, 1)
      love.graphics.printf("YOU LOSE!", 0, sh / 2 - 70, sw, "center")
    end
    love.graphics.setFont(fonts.message)
    love.graphics.setColor(1, 1, 1, 0.58)
    love.graphics.printf("PRESS SPACE TO PLAY AGAIN", 0, sh / 2 + 20, sw, "center")
  end

  love.graphics.setColor(1, 1, 1, 1)
end
