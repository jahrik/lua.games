local cfg   = require("src.config")
local Snake = require("src.snake")

describe("Snake:load", function()
  it("starts with START_LEN segments", function()
    Snake:load()
    assert.equals(Snake:length(), cfg.START_LEN)
  end)

  it("starts alive", function()
    Snake:load()
    assert.is_true(Snake.alive)
  end)

  it("starts moving right", function()
    Snake:load()
    assert.equals(Snake.dir.x, 1)
    assert.equals(Snake.dir.y, 0)
  end)

  it("head is at center of grid", function()
    Snake:load()
    local head = Snake:head()
    assert.equals(head.x, math.floor(cfg.COLS / 2))
    assert.equals(head.y, math.floor(cfg.ROWS / 2))
  end)

  it("resets grow pending", function()
    Snake:load()
    assert.equals(Snake.growPending, 0)
  end)
end)

describe("Snake:setDir", function()
  it("accepts a perpendicular direction", function()
    Snake:load()
    Snake:setDir(0, -1)
    assert.equals(Snake.nextDir.x, 0)
    assert.equals(Snake.nextDir.y, -1)
  end)

  it("ignores a reversal", function()
    Snake:load()  -- moving right (1,0)
    Snake:setDir(-1, 0)
    assert.equals(Snake.nextDir.x, 1)  -- unchanged
    assert.equals(Snake.nextDir.y, 0)
  end)

  it("allows reversing to a valid direction after turning", function()
    Snake:load()
    Snake:setDir(0, 1)   -- turn down
    -- now dir is still right but nextDir is down
    -- after a tick, dir becomes down; then left becomes valid
    local big = cfg.TICK_BASE + 0.01
    Snake:update(big)    -- apply the turn
    Snake:setDir(0, -1)  -- up is now the reverse of down
    assert.equals(Snake.nextDir.x, 0)
    assert.equals(Snake.nextDir.y, 1)  -- ignored
  end)
end)

describe("Snake:update", function()
  it("returns nil before tick fires", function()
    Snake:load()
    local result = Snake:update(0.001)
    assert.is_nil(result)
  end)

  it("returns 'moved' on tick", function()
    Snake:load()
    local result = Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(result, "moved")
  end)

  it("head advances in current direction after tick", function()
    Snake:load()
    local oldHead = {x = Snake:head().x, y = Snake:head().y}
    Snake:update(cfg.TICK_BASE + 0.01)
    local newHead = Snake:head()
    assert.equals(newHead.x, oldHead.x + 1)
    assert.equals(newHead.y, oldHead.y)
  end)

  it("length stays the same without eating", function()
    Snake:load()
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake:length(), cfg.START_LEN)
  end)

  it("returns 'died' on wall collision (right wall)", function()
    Snake:load()
    Snake.body[1].x = cfg.COLS  -- place head at right edge
    local result = Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(result, "died")
    assert.is_false(Snake.alive)
  end)

  it("returns 'died' on wall collision (left wall)", function()
    Snake:load()
    Snake:setDir(-1, 0)
    Snake.body[1].x = 1
    Snake.body[2].x = 2  -- prevent body blocking
    Snake.body[3].x = 3
    local result = Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(result, "died")
  end)

  it("returns 'died' on wall collision (top wall)", function()
    Snake:load()
    Snake:setDir(0, -1)
    Snake.body[1].y = 1
    local result = Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(result, "died")
  end)

  it("returns 'died' on wall collision (bottom wall)", function()
    Snake:load()
    Snake:setDir(0, 1)
    Snake.body[1].y = cfg.ROWS
    local result = Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(result, "died")
  end)

  it("does not move after death", function()
    Snake:load()
    Snake.body[1].x = cfg.COLS
    Snake:update(cfg.TICK_BASE + 0.01)  -- dies here
    local headX = Snake:head().x
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake:head().x, headX)
  end)

  it("applies nextDir on tick", function()
    Snake:load()
    Snake:setDir(0, 1)
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake.dir.x, 0)
    assert.equals(Snake.dir.y, 1)
  end)
end)

describe("Snake:eat", function()
  it("grows by one segment after eating and moving", function()
    Snake:load()
    Snake:eat()
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake:length(), cfg.START_LEN + 1)
  end)

  it("multiple eats queue multiple growths", function()
    Snake:load()
    Snake:eat()
    Snake:eat()
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake:length(), cfg.START_LEN + 1)
    Snake:update(cfg.TICK_BASE + 0.01)
    assert.equals(Snake:length(), cfg.START_LEN + 2)
  end)
end)

describe("Snake:occupies", function()
  it("returns true for head position", function()
    Snake:load()
    local head = Snake:head()
    assert.is_true(Snake:occupies(head.x, head.y))
  end)

  it("returns true for body segment", function()
    Snake:load()
    local seg = Snake.body[2]
    assert.is_true(Snake:occupies(seg.x, seg.y))
  end)

  it("returns false for empty cell", function()
    Snake:load()
    assert.is_false(Snake:occupies(1, 1))
  end)
end)

describe("Snake tick timing", function()
  it("accumulates sub-tick updates correctly", function()
    Snake:load()
    local halfTick = cfg.TICK_BASE / 2
    local r1 = Snake:update(halfTick)
    assert.is_nil(r1)
    local r2 = Snake:update(halfTick + 0.01)
    assert.equals(r2, "moved")
  end)

  it("respects a custom tickInterval", function()
    Snake:load()
    Snake.tickInterval = 0.05
    Snake.tickTimer    = 0.05  -- sync timer to new interval
    local r1 = Snake:update(0.04)
    assert.is_nil(r1)
    local r2 = Snake:update(0.02)
    assert.equals(r2, "moved")
  end)
end)
