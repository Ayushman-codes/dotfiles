#!/usr/bin/env bash
# Syntax-check every Hyprland Lua file, then show Hyprland's own errors.
status=0
for f in ~/.config/hypr/hyprland.lua ~/.config/hypr/modules/*.lua; do
  luac -p "$f" && echo "OK $f" || status=1
done
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then hyprctl configerrors; fi
exit $status
