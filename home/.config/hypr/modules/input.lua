hl.config({
  input = {
    kb_layout = "us",
    kb_variant = "",
    kb_options = "",               -- e.g. "caps:escape" to turn Caps Lock into Escape

     numlock_by_default = true,
     repeat_rate = 35,          -- key repeats per second
     repeat_delay = 250,        -- ms before repeat starts

     follow_mouse = 1,
     sensitivity = 0,              -- -1.0 to 1.0, 0 = no change
     accel_profile = "flat",       -- "flat" or "adaptive"

     touchpad = {
          natural_scroll       = false,     -- true = scroll like a phone
          disable_while_typing = true,
          clickfinger_behavior = true,      -- 1/2/3 finger click = left/right/middle
          scroll_factor        = 0.8,
        },
   },
})

-- Three-finger horizontal swipe switches workspace (from the default example config).
hl.gesture({
   fingers   = 3,
   direction = "horizontal",
   action    = "workspace",
 })
