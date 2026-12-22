#!/bin/bash
# Exit immediately if the module is already loaded
if lsmod | grep -q razer; then
    exit 0
fi

echo "OpenRazer module missing — rebuilding..."
trap 'sudo steamos-readonly enable 2>/dev/null' EXIT

sudo steamos-readonly disable

sudo pacman-key --init 2>/dev/null
sudo pacman-key --populate archlinux holo 2>/dev/null
sudo pacman -S --noconfirm base-devel git dkms linux-neptune-headers

cd /opt/openrazer-steamos/source
makepkg -sri --noconfirm

sudo gpasswd -a deck plugdev 2>/dev/null
sudo gpasswd -a deck openrazer 2>/dev/null
sudo systemctl --user enable --now openrazer-restore.service 2>/dev/null
sudo systemctl --user enable --now openrazer-daemon.service 2>/dev/null

echo "$(date): OpenRazer rebuilt successfully" >> /opt/openrazer-steamos/restore.log
