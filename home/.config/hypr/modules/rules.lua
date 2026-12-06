-------------------------- WINDOW RULES --------------------------

-- Ignore "maximize" requests from apps (from the default example config).
hl.window_rule({
   name = "suppress-maximize-events",
   match = { class = ".*" },
   suppress_event = "maximize",
 })

-- Fix drag glitches with XWayland popups (from the default example config).
hl.window_rule({
   name = "fix-xwayland-drags",
   match = { class = "^$", title = "^$", xwayland = true, float = true, fullscreen = false, pin = false },
   no_focus = true,
 })

-- Helper: float and center a small utility window.
local function float_class(name, class, size)
  hl.window_rule({
     name = name,
     match = { class = class },
     float = true,
     center = true,
     size = size or "900 600",
  })
 end

float_class("float-pavucontrol", "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$", "900 600")
float_class("float-nm-editor",    "^nm-connection-editor$", "700 500")
float_class("float-blueman",      "^(blueman-manager|\\.blueman-manager-wrapped)$", "700 500")
float_class("float-polkit",       "^(hyprpolkitagent|org\\.hyprland\\.hyprpolkitagent)$", "480 240")
float_class("float-file-dialogs", "^xdg-desktop-portal-gtk$", "900 620")

-- Firefox/Zen Picture-in-Picture: small floating window in the bottom-right corner.
hl.window_rule({
  name = "pip",
  match = { title = "^(Picture-in-Picture)$" },
  float = true,
  size = "480 270",
  move = "monitor_w-window_w-20 monitor_h-window_h-20",

  keep_aspect_ratio = true,
 })

-- Slightly transparent terminal so the blur shows through: "active inactive".
hl.window_rule({
   name = "terminal-opacity",
   match = { class = "^(Alacritty)$" },
   opacity = "0.92 0.85",
 })

-- Video players stay fully opaque.
hl.window_rule({
   name = "opaque-video",
   match = { class = "^(mpv|vlc)$" },
   opaque = true,
 })

-- Do not let the screen lock or sleep while something is fullscreen (video, games).
hl.window_rule({
   name = "idle-inhibit-fullscreen",
   match = { class = ".*" },
   idle_inhibit = "fullscreen",
 })

-------------------------- LAYER RULES ---------------------------
-- Blur the bar, launcher and notifications. ignore_alpha keeps blur off fully
-- transparent pixels so the bar gaps do not get a gray box.

hl.layer_rule({ name = "blur-waybar", match = { namespace = "waybar" },
                blur = true, ignore_alpha = 0.2 })
hl.layer_rule({ name = "blur-rofi", match = { namespace = "rofi" },
                blur = true, ignore_alpha = 0.5 })
hl.layer_rule({ name = "blur-swaync-cc", match = { namespace = "swaync-control-center" },
                blur = true, ignore_alpha = 0.5 })
hl.layer_rule({ name = "blur-swaync-notif", match = { namespace = "swaync-notification-window" },
                blur = true, ignore_alpha = 0.5 })

-- The screenshot selection overlay (slurp) should appear instantly.
hl.layer_rule({ name = "no-anim-selection", match = { namespace = "selection" }, no_anim = true })

----------------------- WORKSPACE RULES --------------------------
-- Keep workspaces 1-5 alive even when empty, so the bar always shows them.
for i = 1, 5 do
  hl.workspace_rule({ workspace = i, persistent = true })
end

-- "Smart gaps": no gaps or border when a workspace has a single window.
-- Uncomment all four blocks to enable (selectors from the default example config).
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({ name = "no-gaps-wtv1", match = { float = false, workspace = "w[tv1]" },
--                  border_size = 0, rounding = 0 })
-- hl.window_rule({ name = "no-gaps-f1",   match = { float = false, workspace = "f[1]" },
--                  border_size = 0, rounding = 0 })
