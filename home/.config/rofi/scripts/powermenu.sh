#!/usr/bin/env bash
# Power menu built on rofi -dmenu.
choose() {
  printf '%s\n' "$@" | rofi -dmenu -i -p "$PROMPT" \
    -theme-str 'window {width: 340px;} listview {lines: 5;}'
}

PROMPT="Power"
choice=$(choose "Lock" "Logout" "Suspend" "Reboot" "Shutdown")

confirm() {
  PROMPT="Are you sure?"
  [ "$(choose "No" "Yes")" = "Yes" ]
}

case "$choice" in
  Lock)     pidof hyprlock || hyprlock ;;
  Logout)   hyprctl dispatch 'hl.dsp.exit()' ;;
  Suspend) systemctl suspend ;;
  Reboot)   confirm && systemctl reboot ;;
  Shutdown) confirm && systemctl poweroff ;;

esac
