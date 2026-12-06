hl.on("hyprland.start", function()
   -- Give systemd user services and D-Bus activated apps the Wayland environment.
   hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP")

      -- Authentication prompts.
      hl.exec_cmd("systemctl --user start hyprpolkitagent")

      -- Desktop shell.
      hl.exec_cmd("hyprpaper")
      hl.exec_cmd("waybar")
      hl.exec_cmd("swaync")
      hl.exec_cmd("hypridle")

      -- Tray applets.
      hl.exec_cmd("nm-applet --indicator")
      hl.exec_cmd("blueman-applet")

   -- Clipboard history.
   hl.exec_cmd("wl-paste --type text --watch cliphist store")
   hl.exec_cmd("wl-paste --type image --watch cliphist store")
 end)
