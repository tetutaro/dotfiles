# install and setup xremap

Emacs-like key bindings for specific applications (Chrome, Slack, ...).
xremap remaps keys at the evdev level,
so it also works in Wayland native applications and inside web pages
(Google Docs, Slack, ...), where AutoKey (X11 only) does not.

## What this does

* install xremap with a feature for the desktop (if the binary is missing
  or was built with another feature; recorded in `~/.config/xremap/.feature`)
    * Ubuntu (GNOME Shell): `gnome`
        * application-specific remapping via the GNOME Shell extension
          [Xremap](https://extensions.gnome.org/extension/5060/xremap/)
          (`xremap@k0kubun.com`), which is installed and enabled too
    * Ubuntu Budgie (labwc): `wlroots`
* add the user to the `input` group (if not yet)
    * NOTE: every process of the user can read all key inputs
* make `/dev/uinput` writable by the `input` group
    * add `/etc/udev/rules.d/80-uinput.rules` (if neither it nor
      `80-uinput.rules` of the ydotool package exists):
      `KERNEL=="uinput", GROUP="input", MODE="0660", OPTIONS+="static_node=uinput"`
    * uinput is built into the Ubuntu kernel, so no module needs loading
* create symbolic links of config files
    * `config.yml` -> `~/.config/xremap/config.yml`
    * `xremap.desktop` -> `~/.config/autostart/xremap.desktop`

## What to do

* `> ./install.sh`
* re-login
    * the GNOME Shell extension is loaded only after re-login on Wayland

## Tips

* names of applications (`application.only` in `config.yml`)
    * GNOME: WM_CLASS of the focused window (e.g. `Google-chrome`)
        * `> busctl --user call org.gnome.Shell /com/k0kubun/Xremap com.k0kubun.Xremap ActiveWindow`
    * labwc: `> wlrctl toplevel list`
    * Chrome PWAs (e.g. installed Slack) have their own names (`chrome-<id>-Default`)
* check the setup
    * `> ls -l /dev/uinput` (should be `root input` and `crw-rw----`)
    * `> gnome-extensions list --enabled | grep xremap`
* run manually to see what happens
    * `> xremap --watch=device ~/.config/xremap/config.yml`
* see why a remap does not match (key names and detected application)
    * `> RUST_LOG=debug xremap --watch=device ~/.config/xremap/config.yml`
* if web apps (Google Docs, Slack) treat a remapped key wrongly
  (e.g. `Ctrl-F` moves by a word), add `keypress_delay_ms: 10`
  to the top level of `config.yml`
* GNOME `gtk-key-theme` = `'Emacs'` gives Emacs keys only to plain text fields
  of Chrome (address bar, `<input>`, `<textarea>`),
  not to editors of web apps (Google Docs/Slides, Slack); xremap does
    * it does not conflict with xremap (xremap rewrites keys first),
      so keeping or resetting it is up to you:
      `> gsettings set org.gnome.desktop.interface gtk-key-theme 'Default'`
* modifiers changed by XKB (e.g. `ctrl:nocaps` of Budgie) are invisible to xremap
    * so `config.yml` also maps CapsLock to Ctrl with `modmap`
* `Ctrl-O` in Chrome/JupyterLab is sent as `Henkan` to toggle the IME
    * add `Henkan` to the trigger keys of fcitx5 (`fcitx5-configtool`)
