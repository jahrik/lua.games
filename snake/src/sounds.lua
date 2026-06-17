local Sounds  = {}
local sources = {}

local function beep(freq, duration, volume, shape)
  local rate    = 44100
  local samples = math.floor(rate * duration)
  local data    = love.sound.newSoundData(samples, rate, 16, 1)
  for idx = 0, samples - 1 do
    local t    = idx / rate
    local sine = math.sin(2 * math.pi * freq * t)
    local raw  = shape == "square" and (sine >= 0 and 1 or -1) or sine
    local env  = math.max(0, 1 - t / duration)
    data:setSample(idx, raw * env * volume)
  end
  return love.audio.newSource(data, "static")
end

local function sweep(freqA, freqB, duration, volume, shape)
  local rate    = 44100
  local samples = math.floor(rate * duration)
  local data    = love.sound.newSoundData(samples, rate, 16, 1)
  for idx = 0, samples - 1 do
    local t    = idx / rate
    local frac = t / duration
    local freq = freqA + (freqB - freqA) * frac
    local sine = math.sin(2 * math.pi * freq * t)
    local raw  = shape == "square" and (sine >= 0 and 1 or -1) or sine
    local env  = math.max(0, 1 - frac)
    data:setSample(idx, raw * env * volume)
  end
  return love.audio.newSource(data, "static")
end

function Sounds:load()
  sources.eat     = beep(660, 0.07, 0.5, "square")
  sources.die     = sweep(300, 80, 0.5, 0.7, "sine")
  sources.speedup = sweep(440, 880, 0.12, 0.45, "square")
end

function Sounds:play(name)
  local src = sources[name]
  if src then src:stop(); src:play() end
end

return Sounds
