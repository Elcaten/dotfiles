#!/bin/sh
#
case "$1" in
dark)
    gsettings set org.gnome.desktop.interface color-scheme 'prefer-dark'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'

    mkdir -p "$HOME/.config/gtk-3.0"
    cat > "$HOME/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Adwaita
gtk-application-prefer-dark-theme=1
EOF
    ;;
light)
    gsettings set org.gnome.desktop.interface color-scheme 'default'
    gsettings set org.gnome.desktop.interface gtk-theme 'Adwaita'

    mkdir -p "$HOME/.config/gtk-3.0"
    cat > "$HOME/.config/gtk-3.0/settings.ini" <<'EOF'
[Settings]
gtk-theme-name=Adwaita
gtk-application-prefer-dark-theme=0
EOF
    ;;
*)
    echo "usage: $0 {dark|light}" >&2
    exit 1
    ;;
esac

# gsettings set org.example.app theme "$THEME"
#
# Make already-running GTK3 apps (e.g. the portal file picker) pick it up.
systemctl --user restart xdg-desktop-portal-gtk xdg-desktop-portal 2>/dev/null || true
