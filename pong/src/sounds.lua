local Sounds = {}
local sources = {}

local function beep(freq, duration, volume, shape)
  local rate    = 44100
  local samples = math.floor(rate * duration)
  local data    = love.sound.newSoundData(samples, rate, 16, 1)
  for idx = 0, samples - 1 do
    local sampleTime = idx / rate
    local sine       = math.sin(2 * math.pi * freq * sampleTime)
    local raw        = shape == "square" and (sine >= 0 and 1 or -1) or sine
    local env        = math.max(0, 1 - sampleTime / duration)
    data:setSample(idx, raw * env * volume)
  end
  return love.audio.newSource(data, "static")
end

function Sounds:load()
  sources.hit   = beep(520, 0.07, 0.55, "square")
  sources.wall  = beep(260, 0.06, 0.35, "square")
  sources.score = beep(140, 0.45, 0.75, "sine")
end

function Sounds:play(name)
  local src = sources[name]
  if src then src:stop(); src:play() end
end

return Sounds
