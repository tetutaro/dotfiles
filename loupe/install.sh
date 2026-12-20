#!/usr/bin/bash
. "$(cd "$(dirname "$0")/.." && pwd)/lib/link.sh"

if [[ "x$(flatpak list | grep -i Loupe)" == "x" ]]; then
    flatpak install flathub org.gnome.Loupe
    echo "Papers is installed."
else
    echo "Papers has already installed."
fi

## if Loupe is not recognized, copy .desktop to local
# safe_link /var/lib/flatpak/app/org.gnome.Loupe/current/active/export/share/applications/org.gnome.Loupe.desktop ${HOME}/.local/share/applications/org.gnome.Loupe.desktop
