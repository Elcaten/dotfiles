#!/bin/sh

case "${1:-}" in
    dark|light) mode=$1 ;;
    *) echo "usage: $0 {dark|light} [--init]" >&2; exit 1 ;;
esac

dir="${XDG_CONFIG_HOME:-$HOME/.config}/swayosd"
palette="$dir/alabaster-$mode.css"
[ -r "$palette" ] && [ -r "$dir/hud.css" ] || exit 0

tmp=$(mktemp "$dir/.style.XXXXXX") || exit 1
trap 'rm -f -- "$tmp"' EXIT
cat "$palette" "$dir/hud.css" > "$tmp" || exit 1
if cmp -s "$tmp" "$dir/style.css"; then
    exit 0
fi
mv -fT -- "$tmp" "$dir/style.css" || exit 1

if [ "${2:-}" != "--init" ] && pgrep -u "$(id -u)" -x swayosd-server >/dev/null; then
    hyprctl dispatch 'hl.dsp.exec_cmd("pkill -TERM -u $(id -u) -x swayosd-server; sleep 0.2; exec swayosd-server")'
fi
