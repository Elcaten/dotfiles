-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    -- Update the shared service environment before restarting Darkman so its
    -- wallpaper hook can connect to the current Hyprland session.
    hl.exec_cmd("dbus-update-activation-environment --systemd --all && systemctl --user restart darkman.service")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("xhost +SI:localuser:root")
    hl.exec_cmd("opencode service start")
    hl.exec_cmd("command -v waybar >/dev/null && exec waybar")
    hl.exec_cmd("$HOME/.config/hypr/scripts/start-hyprpaper.sh")
end)
