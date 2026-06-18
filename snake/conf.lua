function love.conf(t)
  t.title   = "Snake"
  t.version = "11.5"

  t.window.width     = 1280
  t.window.height    = 720
  t.window.vsync     = 1
  t.window.resizable = false
  t.window.minwidth  = 1280
  t.window.minheight = 720

  t.modules.joystick = false
  t.modules.physics  = false
  t.modules.sensor   = false
  t.modules.thread   = false
  t.modules.touch    = false
  t.modules.video    = false
end
