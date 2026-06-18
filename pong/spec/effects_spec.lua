local Effects = require("src.effects")

describe("Effects:load", function()
  it("initialises without error", function()
    Effects:load()
  end)

  it("clears any existing sparks and flashes", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    Effects:flash(1, 0, 0)
    Effects:load()
    assert.equals(#Effects:_getSparks(),  0)
    assert.equals(#Effects:_getFlashes(), 0)
  end)
end)

describe("Effects:flash", function()
  it("adds a flash entry", function()
    Effects:load()
    Effects:flash(1, 0, 0)
    assert.equals(#Effects:_getFlashes(), 1)
  end)

  it("stores correct color and lifetime", function()
    Effects:load()
    Effects:flash(0.2, 0.8, 0.5)
    local flash = Effects:_getFlashes()[1]
    assert.equals(flash.red,     0.2)
    assert.equals(flash.grn,     0.8)
    assert.equals(flash.blu,     0.5)
    assert.equals(flash.life,    flash.maxLife)
    assert.is_true(flash.life > 0)
  end)

  it("renders without error", function()
    Effects:load()
    Effects:flash(1, 0, 0)
    Effects:draw()
  end)
end)

describe("Effects:spawnSparks", function()
  it("spawns exactly 14 particles", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    assert.equals(#Effects:_getSparks(), 14)
  end)

  it("accepts custom colour", function()
    Effects:load()
    Effects:spawnSparks(400, 360, 1, 0.5, 0)
    local spark = Effects:_getSparks()[1]
    assert.equals(spark.red, 1)
    assert.equals(spark.grn, 0.5)
    assert.equals(spark.blu, 0)
  end)

  it("uses default colour when none given", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    local spark = Effects:_getSparks()[1]
    assert.equals(spark.red, 0)
    assert.equals(spark.grn, 0.9)
    assert.equals(spark.blu, 1)
  end)

  it("sets spark origin to the given position", function()
    Effects:load()
    Effects:spawnSparks(123, 456)
    local spark = Effects:_getSparks()[1]
    assert.equals(spark.x, 123)
    assert.equals(spark.y, 456)
  end)
end)

describe("Effects:update", function()
  it("ages and removes expired particles", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    Effects:flash(1, 0, 0)
    Effects:update(10)   -- large dt: everything expires
    assert.equals(#Effects:_getSparks(),  0)
    assert.equals(#Effects:_getFlashes(), 0)
  end)

  it("moves sparks by their velocity", function()
    Effects:load()
    Effects:spawnSparks(0, 0)
    local spark          = Effects:_getSparks()[1]
    local startX, startY = spark.x, spark.y
    Effects:update(0.1)
    -- velocity is random but non-zero; at least one axis should have moved
    assert.is_true(spark.x ~= startX or spark.y ~= startY)
  end)

  it("decreases spark lifetime", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    local spark  = Effects:_getSparks()[1]
    local life0  = spark.life
    Effects:update(0.01)
    assert.is_true(spark.life < life0)
  end)

  it("keeps live particles alive with small dt", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    Effects:update(0.001)
    assert.equals(#Effects:_getSparks(), 14)
  end)

  it("draws without error after update", function()
    Effects:load()
    Effects:spawnSparks(400, 360)
    Effects:update(0.01)
    Effects:draw()
  end)
end)

describe("Effects:draw", function()
  it("runs without error when empty", function()
    Effects:load()
    Effects:draw()
  end)
end)
