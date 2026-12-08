#!/bin/sh

themes="$HOME/.config/snappy-switcher/themes"
current_theme="$themes/current-theme.ini"
mode=${1:-}

if [ "$mode" = "--init" ]; then
    if ! mode=$(darkman get 2>/dev/null); then
        [ -L "$current_theme" ] && [ -r "$current_theme" ] && exit 0
        mode=dark
    fi
fi

case "$mode" in
    dark) theme=liquid-glassB.ini ;;
    light) theme=liquid-glassW.ini ;;
    *)
        echo "usage: $0 {dark|light|--init}" >&2
        exit 1
        ;;
esac

if [ ! -r "$themes/$theme" ]; then
    echo "Snappy Switcher theme is missing or unreadable: $themes/$theme" >&2
    exit 1
fi
ln -sfnT "$theme" "$current_theme" || exit 1

# At login the daemon reads the link when it starts.
[ "$1" = "--init" ] && exit 0

if [ -n "${XDG_RUNTIME_DIR:-}" ]; then
    socket="$XDG_RUNTIME_DIR/snappy-switcher.sock"
else
    socket="/tmp/snappy-switcher-$(id -u).sock"
fi
if [ -S "$socket" ]; then
    "$HOME/.local/bin/snappy-switcher" --reload-config
fi
