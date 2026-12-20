#!/usr/bin/bash
. "$(cd "$(dirname "$0")/.." && pwd)/lib/link.sh"

if [[ "x$(flatpak list | grep -i Drawing)" == "x" ]]; then
    flatpak install flathub com.github.maoschanz.drawing
    echo "drawing is installed."
else
    echo "drawing has already installed."
fi

## if drawing is not recognized, copy .desktop to local
# safe_link /var/lib/flatpak/app/com.github.maoschanz.drawing/current/active/export/share/applications/com.github.maoschanz.drawing.desktop ${HOME}/.local/share/applications/com.maoschanz.drawing.desktop
