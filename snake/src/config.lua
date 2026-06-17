local cfg = {}
cfg.CELL        = 20     -- pixels per grid cell
cfg.COLS        = 64     -- grid columns  (1280 / 20)
cfg.ROWS        = 33     -- grid rows     ((720-60) / 20)
cfg.OFFSET_Y    = 60     -- header height in pixels
cfg.START_LEN   = 3      -- initial snake length
cfg.TICK_BASE   = 0.12   -- seconds per move at level 0
cfg.TICK_MIN    = 0.05   -- fastest possible tick
cfg.TICK_DECAY  = 0.85   -- multiplier per speed level
cfg.SPEED_UP    = 5      -- food eaten per level increase
return cfg
