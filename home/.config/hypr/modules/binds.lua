local p    = require("modules.programs")
local mod = "SUPER"
local home = os.getenv("HOME")

-- Small helpers to keep the lines short.
local function run(keys, cmd, flags) hl.bind(keys, hl.dsp.exec_cmd(cmd), flags) end
local HOLD   = { repeating = true }                   -- keep firing while the key is held
local LOCKED = { locked = true }                      -- also works on the lock screen
local LOCKED_HOLD = { locked = true, repeating = true }
local scripts = home .. "/.config/rofi/scripts/"

--------------------------- APPS ---------------------------
run(mod .. " + Return", p.terminal)
run(mod .. " + B",      p.browser)
run(mod .. " + E",      p.fileManager)

-- "pkill rofi ||" makes the same key close the launcher if it is already open.
run(mod .. " + Space", "pkill rofi || " .. p.launcher)
run(mod .. " + V",      "pkill rofi || " .. scripts .. "clipboard.sh")
run(mod .. " + X",      "pkill rofi || " .. scripts .. "powermenu.sh")
run(mod .. " + N",      "swaync-client -t -sw")
run(mod .. " + L",      "pidof hyprlock || hyprlock")
run(mod .. " + SHIFT + C", "hyprpicker -a")

--------------------------- WINDOWS ----------------------------
hl.bind(mod .. " + Q",         hl.dsp.window.close())
hl.bind(mod .. " + CTRL + Q", hl.dsp.window.kill())
hl.bind(mod .. " + F",         hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + T",         hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + P",         hl.dsp.window.pseudo())
hl.bind(mod .. " + J",         hl.dsp.layout("togglesplit"))     -- dwindle layout only

-- Cycle windows with ALT+Tab (several dispatchers in one bind use a function + hl.dispatch).
hl.bind("ALT + Tab", function()
  hl.dispatch(hl.dsp.window.cycle_next())
  hl.dispatch(hl.dsp.window.alter_zorder({ mode = "top" }))
end)

-- Focus and move with the arrow keys.
for _, dir in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(mod .. " + " .. dir,         hl.dsp.focus({ direction = dir }))
  hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

-- Resize in steps of 40 pixels; hold to repeat.
local function grow(x, y) return hl.dsp.window.resize({ x = x, y = y, relative = true }) end
hl.bind(mod .. " + CTRL + left", grow(-40, 0), HOLD)
hl.bind(mod .. " + CTRL + right", grow(40, 0), HOLD)
hl.bind(mod .. " + CTRL + up",    grow(0, -40), HOLD)
hl.bind(mod .. " + CTRL + down", grow(0, 40), HOLD)

-------------------------- WORKSPACES --------------------------
-- SUPER + 1..0 switches, SUPER + SHIFT + 1..0 moves the window (10 maps to key 0).
for i = 1, 10 do
  local key = i % 10
  hl.bind(mod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
  hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

hl.bind(mod .. " + ALT + left", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + ALT + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + mouse_up",        hl.dsp.focus({ workspace = "e-1" }))

-- Scratchpad: a hidden "special" workspace you toggle on and off.
hl.bind(mod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Mouse: SUPER + left drag moves, SUPER + right drag resizes.
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

------------------------- SCREENSHOTS --------------------------
-- hyprshot saves to the folder and also copies to the clipboard.
local shots = "$HOME/Pictures/Screenshots"
run("Print",         "hyprshot -m region -o " .. shots)
run("SHIFT + Print", "hyprshot -m window -o " .. shots)
run("CTRL + Print", "hyprshot -m output -o " .. shots)

------------------- VOLUME, BRIGHTNESS, MEDIA ----------------
run("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+", LOCKED_HOLD)
run("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-",      LOCKED_HOLD)
run("XF86AudioMute",         "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle",    LOCKED)
run("XF86AudioMicMute",      "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle",  LOCKED)
run("XF86MonBrightnessUp",   "brightnessctl -e4 -n2 set 5%+",                 LOCKED_HOLD)
run("XF86MonBrightnessDown", "brightnessctl -e4 -n2 set 5%-",                 LOCKED_HOLD)

run("XF86AudioPlay", "playerctl play-pause", LOCKED)
run("XF86AudioPause", "playerctl play-pause", LOCKED)
run("XF86AudioNext", "playerctl next",        LOCKED)
run("XF86AudioPrev", "playerctl previous",    LOCKED)

--------------------------- SESSION --------------------------
run(mod .. " + SHIFT + R", "hyprctl reload")
-- Same exit command as the default example config (uses hyprshutdown if installed).
run(mod .. " + SHIFT + M",
    "command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'")
