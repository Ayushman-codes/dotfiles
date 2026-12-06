local c = require("modules.colors")

-- "rgba(cba6f7ff)" from a hex string and an optional alpha (default fully opaque).
local function rgba(hex, alpha)
  return "rgba(" .. hex .. (alpha or "ff") .. ")"
end

hl.config({
  general = {
    gaps_in = 5,                 -- between windows
    gaps_out = 12,               -- between windows and screen edge
    border_size = 2,

       col = {
          active_border   = { colors = { rgba(c.accent), rgba(c.accent2) }, angle = 45 },
          inactive_border = rgba(c.surface1, "aa"),
       },

       resize_on_border = true,   -- drag borders and gaps with the mouse to resize
       allow_tearing    = false,
       layout           = "dwindle",
  },

  decoration = {
    rounding       = 12,
    rounding_power = 3,            -- 2 = circle corner, higher = squarer ("squircle")

       active_opacity   = 1.0,
       inactive_opacity = 1.0,     -- per-app transparency lives in rules.lua

       shadow = {
          enabled      = true,
          range        = 18,
          render_power = 3,
          color        = rgba(c.crust, "ee"),
       },

       blur = {
          enabled = true,
          size     = 6,
          passes   = 3,            -- more passes = smoother but heavier; 2 is fine on battery
          vibrancy = 0.17,
          noise    = 0.02,
       },
  },

  dwindle = {
     preserve_split = true,        -- keep the split direction when windows close
  },

  misc = {
     force_default_wallpaper = 0,          -- no anime mascot wallpaper
     disable_hyprland_logo   = true,
     mouse_move_enables_dpms = true,       -- wake the screen on mouse movement
     key_press_enables_dpms = true,        -- wake the screen on a key press
  },
 })
