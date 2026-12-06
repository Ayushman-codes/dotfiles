-- Outputs. List yours with: hyprctl monitors all
local scale = 1   -- must divide 1920x1080 cleanly: 1, 1.25, 1.5, 2 are valid

hl.monitor({
   output   = "eDP-1",
   mode     = "1920x1080@144",
   position = "0x0",
   scale    = scale,
})

-- Anything else you plug in: preferred mode, placed to the right.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })
