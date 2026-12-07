#!/bin/sh
case "$1" in
    dark|light) ;;
    *)
        echo "usage: $0 {dark|light}" >&2
        exit 1
        ;;
esac

dir="${XDG_CONFIG_HOME:-$HOME/.config}/rofi"
theme="alabaster-$1"
[ -r "$dir/themes/$theme.rasi" ] || exit 0

tmp=$(mktemp "$dir/.current-theme.XXXXXX") || exit 1
trap 'rm -f "$tmp"' EXIT
printf '@theme "%s"\n' "$theme" > "$tmp" || exit 1
mv -fT "$tmp" "$dir/current-theme.rasinc"
