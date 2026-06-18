local checkCollision = require("src.collision")

describe("checkCollision", function()
  it("detects overlap", function()
    local rectA = {x=0, y=0, width=10, height=10}
    local rectB = {x=5, y=5, width=10, height=10}
    assert.is_true(checkCollision(rectA, rectB))
  end)

  it("returns false when apart horizontally", function()
    local rectA = {x=0,  y=0, width=10, height=10}
    local rectB = {x=20, y=0, width=10, height=10}
    assert.is_false(checkCollision(rectA, rectB))
  end)

  it("returns false when apart vertically", function()
    local rectA = {x=0, y=0,  width=10, height=10}
    local rectB = {x=0, y=20, width=10, height=10}
    assert.is_false(checkCollision(rectA, rectB))
  end)

  it("returns false when edges are touching but not overlapping", function()
    local rectA = {x=0,  y=0, width=10, height=10}
    local rectB = {x=10, y=0, width=10, height=10}
    assert.is_false(checkCollision(rectA, rectB))
  end)

  it("detects overlap when one rect is inside the other", function()
    local rectA = {x=0,  y=0,  width=100, height=100}
    local rectB = {x=10, y=10, width=10,  height=10}
    assert.is_true(checkCollision(rectA, rectB))
  end)
end)
