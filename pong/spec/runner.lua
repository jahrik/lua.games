-- Run from pong/: luajit spec/runner.lua
require("spec.helpers")

require("spec.collision_spec")
require("spec.ball_spec")
require("spec.ai_spec")
require("spec.player_spec")
require("spec.effects_spec")
require("spec.sounds_spec")

local pass, fail = getResults()
io.write(string.format("\n%d passed, %d failed\n", pass, fail))
if fail > 0 then os.exit(1) end
