local Sounds = require("src.sounds")

describe("Sounds:load", function()
  it("creates all sources without error", function()
    Sounds:load()
  end)
end)

describe("Sounds:play", function()
  it("plays hit without error", function()
    Sounds:load()
    Sounds:play("hit")
  end)

  it("plays wall without error", function()
    Sounds:load()
    Sounds:play("wall")
  end)

  it("plays score without error", function()
    Sounds:load()
    Sounds:play("score")
  end)

  it("does nothing for an unknown sound name", function()
    Sounds:load()
    Sounds:play("nonexistent")
  end)

  it("does nothing when called before load", function()
    -- sources table is empty; play must not error
    Sounds:play("hit")
  end)
end)
