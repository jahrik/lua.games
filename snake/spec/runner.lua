-- Run from snake/: luajit spec/runner.lua
require("spec.helpers")

require("spec.snake_spec")
require("spec.food_spec")
require("spec.effects_spec")
require("spec.sounds_spec")

local pass, fail = getResults()
io.write(string.format("\n%d passed, %d failed\n", pass, fail))
if fail > 0 then os.exit(1) end
