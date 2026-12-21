#!/bin/bash
. "$(cd "$(dirname "$0")/.." && pwd)/lib/link.sh"
## check dependencies
os=$(uname -s)
if [ "${os}" != "Linux" ]; then
    exit 0
fi

# xremap needs a feature to know the focused application:
#   gnome   : Ubuntu (GNOME Shell) via the xremap GNOME Shell extension
#   wlroots : Ubuntu Budgie (labwc) via wlr-foreign-toplevel
case "${XDG_CURRENT_DESKTOP}" in
    *GNOME*) feature=gnome ;;
    *) feature=wlroots ;;
esac

if [ ! -d ${HOME}/.config/xremap ]; then
    mkdir -p ${HOME}/.config/xremap
fi

# rebuild if the binary is missing or was built with another feature
feature_file=${HOME}/.config/xremap/.feature
if [ ! -x ${HOME}/.cargo/bin/xremap ] || \
        [ "$(cat ${feature_file} 2>/dev/null)" != "${feature}" ]; then
    echo "install xremap (feature: ${feature})"
    cargo install xremap --features ${feature} --force && \
        echo ${feature} > ${feature_file}
fi

# xremap reads /dev/input/event* and writes /dev/uinput (both group input)
if ! id -nG | grep -qw input; then
    echo "add ${USER} to the input group (re-login required)"
    sudo usermod -aG input ${USER}
fi
# make /dev/uinput writable by the input group
# (ydotool installs 80-uinput.rules that does the same)
if [ ! -e /etc/udev/rules.d/80-uinput.rules ] && \
        [ ! -e /usr/lib/udev/rules.d/80-uinput.rules ]; then
    echo "add udev rule for /dev/uinput"
    echo 'KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"' | \
        sudo tee /etc/udev/rules.d/80-uinput.rules > /dev/null
    sudo udevadm control --reload
    sudo udevadm trigger --name-match=uinput
fi

# GNOME Shell extension that tells xremap the focused application
if [ "${feature}" = "gnome" ]; then
    uuid=xremap@k0kubun.com
    if ! gnome-extensions info ${uuid} > /dev/null 2>&1; then
        echo "install GNOME Shell extension ${uuid}"
        shell=$(gnome-shell --version | sed -E 's/^GNOME Shell ([0-9]+).*/\1/')
        url=$(curl -fsSL "https://extensions.gnome.org/extension-info/?uuid=${uuid}&shell_version=${shell}" | \
            jq -r '.download_url // empty')
        if [ -n "${url}" ]; then
            zip=$(mktemp --suffix=.zip)
            curl -fsSL -o ${zip} "https://extensions.gnome.org${url}" && \
                gnome-extensions install --force ${zip}
            rm -f ${zip}
        else
            echo "no ${uuid} for GNOME Shell ${shell}" >&2
        fi
    fi
    # the extension becomes available after re-login on Wayland
    enabled=$(gsettings get org.gnome.shell enabled-extensions)
    if ! echo "${enabled}" | grep -q "'${uuid}'"; then
        gnome-extensions enable ${uuid} 2>/dev/null || \
            gsettings set org.gnome.shell enabled-extensions \
                "$(echo "${enabled}" | \
                    sed -E "s/^@as \[\]$/[]/; s/\]$/, '${uuid}']/; s/^\[, /[/")"
    fi
fi

safe_link ${PWD}/config.yml ${HOME}/.config/xremap/config.yml
safe_link ${PWD}/xremap.desktop ${HOME}/.config/autostart/xremap.desktop
