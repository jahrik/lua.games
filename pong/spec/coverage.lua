-- Run from pong/: luajit spec/coverage.lua
require("spec.helpers")

local hits = {}

debug.sethook(function()
  local info = debug.getinfo(2, "Sl")
  if not info or not info.source then return end
  local src = info.source:match("^@%.?/?(src/.+)$")
  if not src then return end
  local srcHits = hits[src] or {}
  srcHits[info.currentline] = (srcHits[info.currentline] or 0) + 1
  hits[src] = srcHits
end, "l")

require("spec.collision_spec")
require("spec.ball_spec")
require("spec.ai_spec")
require("spec.player_spec")
require("spec.effects_spec")
require("spec.sounds_spec")

debug.sethook()

local pass, fail = getResults()
io.write(string.format("\n%d passed, %d failed\n", pass, fail))

io.write("\n── Coverage ─────────────────────────────────────────\n")

local function read_lines(path)
  local lines, file = {}, io.open(path, "r")
  if not file then return lines end
  for line in file:lines() do lines[#lines + 1] = line end
  file:close()
  return lines
end

local skip = {
  "^%s*$", "^%s*%-%-", "^%s*end", "^%s*else", "^%s*elseif",
  "^%s*then", "^%s*do", "^%s*repeat", "^%s*until", "^%s*}",
  -- LuaJIT never fires a line event for these; the closing `end` fires instead
  "^%s*local%s+function", "^%s*return%s+function",
}

local sources = {}
local proc = io.popen("find src -name '*.lua' | sort")
for path in proc:lines() do sources[#sources + 1] = path end
proc:close()

local total_hit, total_exec = 0, 0

for _, path in ipairs(sources) do
  local lines    = read_lines(path)
  local fileHits = hits[path] or {}
  local hit, exec = 0, 0

  for idx, line in ipairs(lines) do
    local is_skip = false
    for _, pat in ipairs(skip) do
      if line:match(pat) then is_skip = true; break end
    end
    if not is_skip then
      exec = exec + 1
      if fileHits[idx] then hit = hit + 1 end
    end
  end

  local pct    = exec > 0 and math.floor(hit / exec * 100) or 0
  local filled = math.floor(pct / 100 * 20)
  local bar    = string.rep("█", filled) .. string.rep("░", 20 - filled)
  local color  = pct >= 80 and "\27[32m" or (pct >= 50 and "\27[33m" or "\27[31m")
  io.write(string.format("  %s%s\27[0m  %s%3d%%\27[0m  (%d/%d)  %s\n",
    color, bar, color, pct, hit, exec, path))

  total_hit  = total_hit  + hit
  total_exec = total_exec + exec
end

local total_pct = total_exec > 0 and math.floor(total_hit / total_exec * 100) or 0
io.write(string.format("\n  Total: %d%% (%d/%d executable lines)\n", total_pct, total_hit, total_exec))

if fail > 0 then os.exit(1) end
