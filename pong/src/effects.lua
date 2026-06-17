local Effects = {}
local sparks  = {}
local flashes = {}

function Effects:load()
  sparks  = {}
  flashes = {}
end

function Effects:update(dt)
  for idx = #sparks, 1, -1 do
    local spark = sparks[idx]
    spark.x    = spark.x + spark.vx * dt
    spark.y    = spark.y + spark.vy * dt
    spark.life = spark.life - dt
    if spark.life <= 0 then table.remove(sparks, idx) end
  end
  for idx = #flashes, 1, -1 do
    local flash = flashes[idx]
    flash.life = flash.life - dt
    if flash.life <= 0 then table.remove(flashes, idx) end
  end
end

function Effects:draw()
  local sw = love.graphics.getWidth()
  local sh = love.graphics.getHeight()
  for _, flash in ipairs(flashes) do
    local alpha = (flash.life / flash.maxLife) * 0.28
    love.graphics.setColor(flash.red, flash.grn, flash.blu, alpha)
    love.graphics.rectangle("fill", 0, 0, sw, sh)
  end
  for _, spark in ipairs(sparks) do
    local alpha = spark.life / spark.maxLife
    love.graphics.setColor(spark.red, spark.grn, spark.blu, alpha)
    love.graphics.rectangle("fill", spark.x, spark.y, spark.size, spark.size)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function Effects:spawnSparks(ox, oy, red, grn, blu)
  red, grn, blu = red or 0, grn or 0.9, blu or 1
  for _ = 1, 14 do
    local angle = love.math.random() * math.pi * 2
    local speed = love.math.random(60, 220)
    local life  = love.math.random() * 0.25 + 0.1
    table.insert(sparks, {
      x = ox, y = oy,
      vx = math.cos(angle) * speed,
      vy = math.sin(angle) * speed,
      life = life, maxLife = life,
      size = love.math.random(2, 5),
      red = red, grn = grn, blu = blu,
    })
  end
end

function Effects:flash(red, grn, blu)
  table.insert(flashes, {red=red, grn=grn, blu=blu, life=0.45, maxLife=0.45})
end

-- test accessors (upvalues are reassigned on each load, so getters are needed)
function Effects:_getSparks()  return sparks  end
function Effects:_getFlashes() return flashes end

return Effects
