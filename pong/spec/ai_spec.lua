require("src.ai")

local sh = 720

local function makeBall(bx, by, xVel, yVel)
  return {x=bx, y=by, xVel=xVel, yVel=yVel, height=16}
end

local predictY = Ai._predictY

describe("Ai._predictY", function()
  it("returns nil when ball is moving away (xVel <= 0)", function()
    local ball = makeBall(400, 360, -200, 0)
    assert.is_nil(predictY(ball, 1214, sh))
  end)

  it("predicts direct horizontal path correctly", function()
    -- ball at center moving right at 200, no vertical movement
    -- ai paddle at x=1214, ball at x=400 → time = (1214-400)/200 = 4.07s
    -- pred_y = 360 + 0 * 4.07 = 360 → center = 360 + 8 = 368
    local ball  = makeBall(400, 360, 200, 0)
    local predY = predictY(ball, 1214, sh)
    assert.near(predY, 360 + 16/2, 1)
  end)

  it("handles single wall bounce", function()
    -- ball heading toward top wall then bouncing down
    -- start at y=50, yVel=-300 → hits y=0 then reflects
    -- time to ai: (1214-400)/200 = 4.07s
    -- naive pred_y = 50 + (-300 * 4.07) = -1171 → should reflect to positive
    local ball  = makeBall(400, 50, 200, -300)
    local predY = predictY(ball, 1214, sh)
    assert.is_true(predY >= 0 and predY <= sh)
  end)

  it("keeps prediction within screen bounds", function()
    -- stress: very fast yVel, many bounces expected
    local ball  = makeBall(100, 360, 500, 800)
    local predY = predictY(ball, 1214, sh)
    assert.is_true(predY >= 0 and predY <= sh)
  end)
end)

describe("Ai:load", function()
  it("sets correct dimensions and position", function()
    local cfg = require("src.config")
    Ai:load(1280, sh)
    assert.equals(Ai.width,  cfg.PADDLE_WIDTH)
    assert.equals(Ai.height, cfg.PADDLE_HEIGHT)
    assert.equals(Ai.x,      1280 - cfg.PADDLE_WIDTH - cfg.PADDLE_MARGIN)
    assert.equals(Ai.y,      sh / 2 - cfg.PADDLE_HEIGHT / 2)
    assert.equals(Ai.speed,  cfg.PADDLE_SPEED)
  end)
end)

describe("Ai:update", function()
  it("moves paddle up when ball center is above ai center", function()
    Ai:load(1280, sh)
    Ai.y = sh / 2  -- paddle center at sh/2 + height/2
    local ball = makeBall(400, 0, 200, 0)  -- ball near top
    Ai:update(0.1, ball, sh)
    assert.is_true(Ai.yVel <= 0)  -- moving up or stopped
  end)

  it("moves paddle down when ball center is below ai center", function()
    Ai:load(1280, sh)
    Ai.y = 0  -- paddle at top
    local ball = makeBall(400, sh - 16, 200, 0)  -- ball near bottom
    Ai:update(0.1, ball, sh)
    assert.is_true(Ai.yVel >= 0)
  end)

  it("clamps paddle to top boundary", function()
    Ai:load(1280, sh)
    Ai.y    = 0
    Ai.yVel = -9999
    local ball = makeBall(400, 0, 200, 0)
    Ai:update(1, ball, sh)
    assert.equals(Ai.y, 0)
  end)

  it("clamps paddle to bottom boundary", function()
    Ai:load(1280, sh)
    Ai.y = 0  -- start at top so AI wants to move down toward bottom ball
    local ball = makeBall(400, sh - 16, 200, 0)  -- ball near bottom
    Ai:update(5, ball, sh)  -- large dt: would overshoot without clamp
    assert.equals(Ai.y, sh - Ai.height)
  end)

  it("stops when center is within dead zone of target", function()
    Ai:load(1280, sh)
    -- ball moving away → predictY returns nil → target = ai center itself
    local ball = makeBall(400, 360, -200, 0)
    Ai:update(0.1, ball, sh)
    assert.equals(Ai.yVel, 0)
  end)
end)

describe("Ai:draw", function()
  it("runs without error", function()
    Ai:load(1280, sh)
    Ai:draw()
  end)
end)
