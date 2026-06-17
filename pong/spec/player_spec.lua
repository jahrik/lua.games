require("src.player")
local cfg = require("src.config")

local sw, sh = 1280, 720

describe("Player:load", function()
  it("sets correct dimensions and position", function()
    Player:load(sw, sh)
    assert.equals(Player.width,  cfg.PADDLE_WIDTH)
    assert.equals(Player.height, cfg.PADDLE_HEIGHT)
    assert.equals(Player.x,      cfg.PADDLE_MARGIN)
    assert.equals(Player.y,      sh / 2 - cfg.PADDLE_HEIGHT / 2)
    assert.equals(Player.speed,  cfg.PADDLE_SPEED)
  end)
end)

describe("Player:clamp", function()
  it("clamps y to 0 when above top", function()
    Player:load(sw, sh)
    Player.y = -10
    Player:clamp(sh)
    assert.equals(Player.y, 0)
  end)

  it("clamps y to bottom when below screen", function()
    Player:load(sw, sh)
    Player.y = sh
    Player:clamp(sh)
    assert.equals(Player.y, sh - Player.height)
  end)

  it("leaves y unchanged when in bounds", function()
    Player:load(sw, sh)
    Player.y = 200
    Player:clamp(sh)
    assert.equals(Player.y, 200)
  end)
end)

describe("Player:move", function()
  it("moves up when W is held", function()
    Player:load(sw, sh)
    local start = Player.y
    pressKey("w")
    Player:move(0.1)
    assert.is_true(Player.y < start)
  end)

  it("moves down when S is held", function()
    Player:load(sw, sh)
    local start = Player.y
    pressKey("s")
    Player:move(0.1)
    assert.is_true(Player.y > start)
  end)

  it("does not move when no key is held", function()
    Player:load(sw, sh)
    local start = Player.y
    Player:move(0.1)
    assert.equals(Player.y, start)
  end)

  it("W takes priority over S when both are held", function()
    Player:load(sw, sh)
    Player.y = sh / 2
    local start = Player.y
    pressKey("w")
    pressKey("s")
    Player:move(0.1)
    assert.is_true(Player.y < start)
  end)
end)

describe("Player:update", function()
  it("moves and clamps in one call", function()
    Player:load(sw, sh)
    Player.y = 0
    pressKey("w")
    Player:update(1, sh)
    assert.equals(Player.y, 0)  -- clamped at top after trying to go up
  end)
end)

describe("Player:draw", function()
  it("runs without error", function()
    Player:load(sw, sh)
    Player:draw()
  end)
end)
