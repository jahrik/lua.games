local Effects = {}
local sparks  = {}
local flashes = {}

function Effects:load()
  sparks  = {}
  flashes = {}
end

function Effects:update(dt)
  for idx = #sparks, 1, -1 do
    local s = sparks[idx]
    s.x    = s.x + s.vx * dt
    s.y    = s.y + s.vy * dt
    s.life = s.life - dt
    if s.life <= 0 then table.remove(sparks, idx) end
  end
  for idx = #flashes, 1, -1 do
    local f = flashes[idx]
    f.life = f.life - dt
    if f.life <= 0 then table.remove(flashes, idx) end
  end
end

function Effects:draw()
  local sw = love.graphics.getWidth()
  local sh = love.graphics.getHeight()
  for _, f in ipairs(flashes) do
    local alpha = (f.life / f.maxLife) * 0.28
    love.graphics.setColor(f.red, f.grn, f.blu, alpha)
    love.graphics.rectangle("fill", 0, 0, sw, sh)
  end
  for _, s in ipairs(sparks) do
    local alpha = s.life / s.maxLife
    love.graphics.setColor(s.red, s.grn, s.blu, alpha)
    love.graphics.rectangle("fill", s.x, s.y, s.size, s.size)
  end
  love.graphics.setColor(1, 1, 1, 1)
end

function Effects:spawnSparks(ox, oy, red, grn, blu)
  red, grn, blu = red or 0.4, grn or 1, blu or 0.6
  for _ = 1, 16 do
    local angle = love.math.random() * math.pi * 2
    local speed = love.math.random(50, 200)
    local life  = love.math.random() * 0.3 + 0.1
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
  table.insert(flashes, {red=red, grn=grn, blu=blu, life=0.4, maxLife=0.4})
end

function Effects:_getSparks()  return sparks  end
function Effects:_getFlashes() return flashes end

return Effects
