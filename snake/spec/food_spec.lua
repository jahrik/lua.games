local cfg   = require("src.config")
local Snake = require("src.snake")
local Food  = require("src.food")

describe("Food:spawn", function()
  it("places food within grid column bounds", function()
    Snake:load()
    for _ = 1, 20 do
      Food:spawn(Snake)
      assert(Food.x >= 1 and Food.x <= cfg.COLS,
        "food.x out of bounds: " .. Food.x)
    end
  end)

  it("places food within grid row bounds", function()
    Snake:load()
    for _ = 1, 20 do
      Food:spawn(Snake)
      assert(Food.y >= 1 and Food.y <= cfg.ROWS,
        "food.y out of bounds: " .. Food.y)
    end
  end)

  it("does not spawn on snake head", function()
    Snake:load()
    -- force snake to occupy nearly the whole first row
    Snake.body = {}
    for col = 1, cfg.COLS do
      Snake.body[col] = {x = col, y = 1}
    end
    -- food must land somewhere other than row 1
    math.randomseed(42)
    for _ = 1, 10 do
      Food:spawn(Snake)
      assert(Food.y ~= 1 or not Snake:occupies(Food.x, Food.y),
        "food spawned on snake")
    end
  end)

  it("does not spawn on any snake body segment", function()
    Snake:load()
    for _ = 1, 50 do
      Food:spawn(Snake)
      assert(not Snake:occupies(Food.x, Food.y),
        string.format("food at (%d,%d) overlaps snake", Food.x, Food.y))
    end
  end)
end)
