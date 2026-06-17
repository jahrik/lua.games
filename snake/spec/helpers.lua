-- Shared love mock + test harness. Must be required before any src/ module.

love = {
  _keys = {},
  math     = {},
  graphics = {},
  keyboard = {},
  sound    = {},
  audio    = {},
  timer    = {},
}

love.math.random = function(a, b)
  if not a then return math.random()
  elseif not b then return math.random(a)
  else return math.random(a, b) end
end

love.timer.getTime = function() return 0 end

love.graphics.setColor   = function() end
love.graphics.rectangle  = function() end
love.graphics.printf     = function() end
love.graphics.newFont    = function() return {} end
love.graphics.getWidth   = function() return 1280 end
love.graphics.getHeight  = function() return 720  end

love.keyboard.isDown = function(key) return love._keys[key] or false end

love.sound.newSoundData = function()
  return setmetatable({}, {__index = {setSample = function() end}})
end

love.audio.newSource = function()
  return {stop = function() end, play = function() end}
end

function pressKey(key)  love._keys[key] = true end
function releaseKey(key) love._keys[key] = nil  end
function releaseAll()    love._keys = {}         end

local _pass, _fail = 0, 0

function describe(name, fn)
  io.write("\n" .. name .. "\n")
  fn()
end

function it(name, fn)
  releaseAll()
  local ok, err = pcall(fn)
  if ok then
    _pass = _pass + 1
    io.write("  \27[32m✓\27[0m " .. name .. "\n")
  else
    _fail = _fail + 1
    io.write("  \27[31m✗\27[0m " .. name .. "\n")
    io.write("    " .. tostring(err) .. "\n")
  end
end

local assert_mt = {}
assert_mt.__call  = function(_, v, msg) if not v then error(msg or "assertion failed", 2) end end
assert_mt.__index = {
  equals = function(a, b)
    if a ~= b then error("expected "..tostring(b).." got "..tostring(a), 2) end
  end,
  is_true  = function(v) if not v then error("expected true, got "..tostring(v), 2) end end,
  is_false = function(v) if v then error("expected false, got "..tostring(v), 2) end end,
  is_nil   = function(v) if v ~= nil then error("expected nil, got "..tostring(v), 2) end end,
  near = function(a, b, tol)
    tol = tol or 0.001
    if math.abs(a - b) > tol then
      error(string.format("%s not near %s (±%s)", a, b, tol), 2)
    end
  end,
}
assert = setmetatable({}, assert_mt)

function getResults() return _pass, _fail end
