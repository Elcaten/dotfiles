-- Auto-start config
-- if you dont use UWSM add your auto start programs here, otherwise use XDG autostart https://wiki.archlinux.org/title/XDG_Autostart

hl.on("hyprland.start", function ()
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    hl.exec_cmd("systemctl --user start darkman.service")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("xhost +SI:localuser:root")
    hl.exec_cmd("opencode service start")
    hl.exec_cmd("command -v waybar >/dev/null && exec waybar")
    hl.exec_cmd("command -v hyprpaper >/dev/null && exec hyprpaper")
end)
