#!/usr/bin/bash
. "$(cd "$(dirname "$0")/.." && pwd)/lib/link.sh"

if [[ "x$(flatpak list | grep -i Papers)" == "x" ]]; then
    flatpak install flathub org.gnome.Papers
    echo "Papers is installed."
else
    echo "Papers has already installed."
fi

## if Papers is not recognized, copy .desktop to local
# safe_link /var/lib/flatpak/app/org.gnome.Papers/current/active/export/share/applications/org.gnome.Papers.desktop ${HOME}/.local/share/applications/org.gnome.Papers.desktop
