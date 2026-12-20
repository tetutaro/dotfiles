#!/usr/bin/bash
. "$(cd "$(dirname "$0")/.." && pwd)/lib/link.sh"

if [[ "x$(flatpak list | grep -i SimpleScan)" == "x" ]]; then
    flatpak install flathub org.gnome.SimpleScan
    echo "SimpleScan is installed."
else
    echo "SimpleScan has already installed."
fi

## if SimpleScan is not recognized, copy .desktop to local
# safe_link /var/lib/flatpak/app/org.gnome.SimpleScan/current/active/export/share/applications/org.gnome.SimpleScan.desktop ${HOME}/.local/share/applications/org.gnome.SimpleScan.desktop
