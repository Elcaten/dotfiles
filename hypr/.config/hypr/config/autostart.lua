-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    -- Import the Hyprland session environment before starting user services.
    hl.exec_cmd([[
        if dbus-update-activation-environment --systemd --all; then
            systemctl --user start --no-block hyprpolkitagent.service
            systemctl --user restart darkman.service
        fi
        hook="${XDG_DATA_HOME:-$HOME/.local/share}/darkman/snappy-switcher.sh"
        if [ -x "$hook" ]; then
            "$hook" --init
        fi
        exec "$HOME/.local/bin/snappy-switcher" --daemon
    ]])
    hl.exec_cmd("xhost +SI:localuser:root")
    hl.exec_cmd("opencode service start")
    hl.exec_cmd("command -v waybar >/dev/null && exec waybar")
    hl.exec_cmd("$HOME/.config/hypr/scripts/start-hyprpaper.sh")
    hl.exec_cmd([[
        hook="${XDG_DATA_HOME:-$HOME/.local/share}/darkman/swayosd.sh"
        if [ -x "$hook" ]; then
            mode=$(darkman get 2>/dev/null) || mode=light
            "$hook" "$mode" --init
        fi
        exec swayosd-server
    ]])
end)
