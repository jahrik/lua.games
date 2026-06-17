require("src.ball")
local cfg = require("src.config")

local sw, sh = 1280, 720

local function newBall(bx, by, xVel, yVel)
  Ball.width    = cfg.BALL_SIZE
  Ball.height   = cfg.BALL_SIZE
  Ball.x        = bx
  Ball.y        = by
  Ball.xVel     = xVel
  Ball.yVel     = yVel
  Ball.speed    = math.abs(xVel)
  Ball.hitCount = 0
  Ball.trail    = {}
  return Ball
end

local function makePaddle(px, py)
  return {x=px, y=py, width=cfg.PADDLE_WIDTH, height=cfg.PADDLE_HEIGHT}
end

local offscreen = makePaddle(-9999, -9999)  -- never collides

describe("Ball:move", function()
  it("advances position by velocity * dt", function()
    local ball = newBall(100, 100, 200, 50)
    ball:move(1)
    assert.equals(ball.x, 300)
    assert.equals(ball.y, 150)
  end)

  it("moves negative correctly", function()
    local ball = newBall(100, 100, -200, -50)
    ball:move(0.5)
    assert.equals(ball.x, 0)
    assert.equals(ball.y, 75)
  end)
end)

describe("Ball:collide — walls", function()
  it("bounces off top wall", function()
    local ball  = newBall(400, -1, 0, -100)
    local event = ball:collide(sw, sh, offscreen, offscreen)
    assert.equals(event, "hit_wall")
    assert.equals(ball.y, 0)
    assert.is_true(ball.yVel > 0)
  end)

  it("bounces off bottom wall", function()
    local ball  = newBall(400, sh, 0, 100)
    local event = ball:collide(sw, sh, offscreen, offscreen)
    assert.equals(event, "hit_wall")
    assert.equals(ball.y, sh - ball.height)
    assert.is_true(ball.yVel < 0)
  end)
end)

describe("Ball:collide — scoring", function()
  it("returns scored_ai when ball exits left", function()
    local ball  = newBall(-(cfg.BALL_SIZE + 1), 360, -200, 0)
    local event = ball:collide(sw, sh, offscreen, offscreen)
    assert.equals(event, "scored_ai")
  end)

  it("returns scored_player when ball exits right", function()
    local ball  = newBall(sw + 1, 360, 200, 0)
    local event = ball:collide(sw, sh, offscreen, offscreen)
    assert.equals(event, "scored_player")
  end)
end)

describe("Ball:collide — paddles", function()
  it("bounces off player paddle", function()
    local pad   = makePaddle(50, 310)  -- center at y=360
    local ball  = newBall(pad.x + pad.width - 1, 350, -cfg.BASE_SPEED, 0)
    local event = ball:collide(sw, sh, pad, offscreen)
    assert.equals(event, "hit_paddle")
    assert.is_true(ball.xVel > 0)
  end)

  it("bounces off ai paddle", function()
    local ai    = makePaddle(1214, 310)
    local ball  = newBall(ai.x - cfg.BALL_SIZE + 1, 350, cfg.BASE_SPEED, 0)
    local event = ball:collide(sw, sh, offscreen, ai)
    assert.equals(event, "hit_paddle")
    assert.is_true(ball.xVel < 0)
  end)

  it("does not trigger player paddle when ball moving right", function()
    local pad   = makePaddle(50, 310)
    local ball  = newBall(pad.x, 350, cfg.BASE_SPEED, 0)  -- moving away
    local event = ball:collide(sw, sh, pad, offscreen)
    assert.is_nil(event)
  end)

  it("does not trigger AI paddle when ball moving left", function()
    local ai    = makePaddle(1214, 310)
    local ball  = newBall(ai.x - cfg.BALL_SIZE + 1, 350, -cfg.BASE_SPEED, 0)
    local event = ball:collide(sw, sh, offscreen, ai)
    assert.is_nil(event)
  end)

  it("increments hitCount and raises speed on paddle hit", function()
    local pad  = makePaddle(50, 310)
    local ball = newBall(pad.x + pad.width - 1, 350, -cfg.BASE_SPEED, 0)
    ball.hitCount = 0
    ball:collide(sw, sh, pad, offscreen)
    assert.equals(ball.hitCount, 1)
    assert.equals(ball.speed, cfg.BASE_SPEED + cfg.SPEED_INCREMENT)
  end)

  it("caps speed at MAX_SPEED", function()
    local pad  = makePaddle(50, 310)
    local ball = newBall(pad.x + pad.width - 1, 350, -cfg.BASE_SPEED, 0)
    ball.hitCount = 9999
    ball:collide(sw, sh, pad, offscreen)
    assert.equals(ball.speed, cfg.MAX_SPEED)
  end)
end)

describe("Ball:load", function()
  it("sets size and positions ball at screen center", function()
    Ball:load(sw, sh)
    assert.equals(Ball.width,  cfg.BALL_SIZE)
    assert.equals(Ball.height, cfg.BALL_SIZE)
    assert.equals(Ball.x, sw / 2 - cfg.BALL_SIZE / 2)
    assert.equals(Ball.y, sh / 2 - cfg.BALL_SIZE / 2)
  end)
end)

describe("Ball:reset", function()
  it("resets position to center", function()
    Ball:load(sw, sh)
    Ball.x, Ball.y = 0, 0
    Ball:reset(1, sw, sh)
    assert.equals(Ball.x, sw / 2 - cfg.BALL_SIZE / 2)
    assert.equals(Ball.y, sh / 2 - cfg.BALL_SIZE / 2)
  end)

  it("sets xVel in requested direction", function()
    Ball:load(sw, sh)
    Ball:reset(1,  sw, sh)
    assert.is_true(Ball.xVel > 0)
    Ball:reset(-1, sw, sh)
    assert.is_true(Ball.xVel < 0)
  end)

  it("clears trail and hitCount", function()
    Ball:load(sw, sh)
    Ball.trail    = {{x=1, y=1}}
    Ball.hitCount = 5
    Ball:reset(1, sw, sh)
    assert.equals(#Ball.trail, 0)
    assert.equals(Ball.hitCount, 0)
  end)
end)

describe("Ball:update (integration)", function()
  it("returns event and advances trail", function()
    Ball:load(sw, sh)
    Ball:reset(1, sw, sh)
    Ball.xVel = 200; Ball.yVel = 0
    local event = Ball:update(0.001, sw, sh, offscreen, offscreen)
    assert.is_true(#Ball.trail > 0)
    assert.is_nil(event)  -- very small dt, won't score yet
  end)

  it("caps trail length at 10 entries", function()
    Ball:load(sw, sh)
    Ball:reset(1, sw, sh)
    Ball.xVel = 10; Ball.yVel = 0
    for _ = 1, 20 do
      Ball:update(0.001, sw, sh, offscreen, offscreen)
    end
    assert.is_true(#Ball.trail <= 10)
  end)
end)

describe("Ball:draw", function()
  it("runs without error with empty trail", function()
    Ball:load(sw, sh)
    Ball.trail = {}
    Ball:draw()
  end)

  it("runs without error with trail entries", function()
    Ball:load(sw, sh)
    Ball.trail = {{x=100, y=100}, {x=90, y=90}}
    Ball:draw()
  end)
end)
