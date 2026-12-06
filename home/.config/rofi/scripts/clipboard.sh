#!/usr/bin/env bash
# Pick an entry from clipboard history (filled by cliphist, set up in 5.7).
cliphist list | rofi -dmenu -i -p "Clipboard" | cliphist decode | wl-copy
