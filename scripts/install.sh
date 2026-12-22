#!/bin/bash
set -e

# TTY detection — re-launch in Konsole if needed
if [ -z "$TERM" ] || [ ! -t 1 ]; then
    SCRIPT_PATH="$(readlink -f "$0")"
    if command -v konsole &>/dev/null; then
        konsole --hold -e bash "$SCRIPT_PATH"
    elif command -v xterm &>/dev/null; then
        xterm -e bash "$SCRIPT_PATH"
    else
        echo "No terminal found. Open a terminal and run: bash $SCRIPT_PATH"
        exit 1
    fi
    exit 0
fi

echo "=== OpenRazer Self-Healing Installer for SteamOS ==="

# Determine where this script lives (repo root is two levels up)
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

# Copy entire repo to /opt (persists via offload)
sudo mkdir -p /opt/openrazer-steamos
sudo cp -r "$REPO_ROOT/" /opt/openrazer-steamos/

# Clone OpenRazer source
cd /tmp
rm -rf openrazer-src
git clone --depth 1 https://github.com/openrazer/openrazer openrazer-src
sudo cp -r openrazer-src /opt/openrazer-steamos/source
rm -rf /tmp/openrazer-src

# Stage restore script
sudo cp /opt/openrazer-steamos/scripts/restore.sh /opt/openrazer-steamos/restore.sh
sudo chmod +x /opt/openrazer-steamos/restore.sh

# Install systemd service
sudo cp /opt/openrazer-steamos/systemd/system/openrazer-restore.service /etc/systemd/system/
sudo systemctl daemon-reload
sudo systemctl enable openrazer-restore.service

# Install icon (so the .desktop file can reference it)
sudo mkdir -p /usr/share/icons/hicolor/512x512/apps
sudo cp /opt/openrazer-steamos/icons/openrazer-steamos.png /usr/share/icons/hicolor/512x512/apps/
sudo gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true

# Install .desktop file
sudo cp /opt/openrazer-steamos/openrazer-steamos.desktop /usr/share/applications/

# Clean up /tmp clone
rm -rf /tmp/openrazer-steamos

echo ""
echo "Done. Reboot to activate."
echo "After each SteamOS update, OpenRazer will auto-rebuild on next boot."
