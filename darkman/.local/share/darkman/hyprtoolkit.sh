#!/bin/sh
case "$1" in
    dark|light) ;;
    *)
        echo "usage: $0 {dark|light}" >&2
        exit 1
        ;;
esac

dir="${XDG_CONFIG_HOME:-$HOME/.config}/hypr"
palette="$dir/hyprtoolkit-$1.conf"
[ -r "$palette" ] || exit 0

# Update in place so Hyprtoolkit's file watch sees the change.
printf 'source = %s\n' "$palette" > "$dir/hyprtoolkit.conf"
