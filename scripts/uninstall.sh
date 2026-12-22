#!/bin/bash
set -e

# TTY detection
if [ -z "$TERM" ] || [ ! -t 1 ]; then
    SCRIPT_PATH="$(readlink -f "$0")"
    if command -v konsole &>/dev/null; then
        konsole --hold -e bash "$SCRIPT_PATH"
    elif command -v xterm &>/dev/null; then
        xterm -e bash "$SCRIPT_PATH"
    else
        echo "No terminal found. Run: bash $SCRIPT_PATH"
        exit 1
    fi
    exit 0
fi

echo "=== OpenRazer Self-Heal Uninstaller ==="
read -p "This will remove OpenRazer and all its files. Continue? [y/N] " confirm
[ "$confirm" != "y" ] && exit 0

sudo steamos-readonly disable
trap 'sudo steamos-readonly enable 2>/dev/null' EXIT

# Stop and disable the restore service
sudo systemctl disable --now openrazer-restore.service 2>/dev/null
sudo rm -f /etc/systemd/system/openrazer-restore.service

# Stop and disable the daemon
sudo systemctl --user disable --now openrazer-daemon.service 2>/dev/null

# Remove the package
sudo pacman -Rns --noconfirm openrazer-daemon 2>/dev/null

# Remove /opt (source, scripts, logs)
sudo rm -rf /opt/openrazer-steamos

# Remove icon
sudo rm -f /usr/share/icons/hicolor/512x512/apps/openrazer-steamos.png
sudo gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true

# Remove .desktop file
sudo rm -f /usr/share/applications/openrazer-steamos.desktop

# Remove group memberships
sudo gpasswd -d deck plugdev 2>/dev/null
sudo gpasswd -d deck openrazer 2>/dev/null

sudo systemctl daemon-reload

echo ""
echo "Uninstalled. Reboot to fully unload kernel modules."
