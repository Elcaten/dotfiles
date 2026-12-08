#!/bin/sh

command -v hyprpaper >/dev/null || exit 0
hyprpaper &

for i in 1 2 3 4 5; do
    [ -S "$XDG_RUNTIME_DIR/hypr/$HYPRLAND_INSTANCE_SIGNATURE/.hyprpaper.sock" ] && break
    sleep 1
done

mode=$(darkman get) && "$HOME/.local/share/darkman/wallpaper.sh" "$mode"
