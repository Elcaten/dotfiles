#!/bin/sh
case "$1" in
    dark) image="$HOME/Pictures/ProTell_Wallpaper_Mac.png" ;;
    light) image="$HOME/Pictures/NewestMember_Mac.png" ;;
    *) echo "usage: $0 {dark|light}" >&2; exit 1 ;;
esac

[ -r "$image" ] || exit 1
hyprctl hyprpaper wallpaper ",$image"
