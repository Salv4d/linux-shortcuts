# Linux shortcuts

System-wide keyboard shortcuts built on [keyd](https://github.com/rvaiya/keyd), which remaps keys below the desktop, so they do not depend on X11 or Wayland.

| Keys | Action |
| --- | --- |
| Caps Lock | Left click; hold to drag |
| Ctrl / Shift + Caps Lock | Ctrl / Shift + click |
| Super + Caps Lock | Right click |
| Super + Shift + Caps Lock | Middle click |
| Super + Shift + S | Copy a screen area to the clipboard (sends Ctrl + Shift + Print, the Cinnamon shortcut) |
| Alt + Caps Lock | Toggle the original Caps Lock |
| Ctrl + Q | Alt + F4 (close the window) |
| Ctrl + Shift + Q | The original Ctrl + Q |
| Super + V, or keys of your choice | Clipboard history (optional, see below) |

## Usage

```
git clone https://github.com/Salv4d/linux-shortcuts
cd linux-shortcuts
./install.sh
```

- Run `install.sh` without sudo; it asks for the password when needed.
- To change a shortcut, edit `shortcuts.conf` and run `./install.sh` again.
- To remove the shortcuts, run `./uninstall.sh`.

### Optional: clipboard history

`install.sh` asks whether you want it and which keys to use. It installs [CopyQ](https://github.com/hluk/CopyQ) and requires Cinnamon or an X11 session. To skip the question:

```
./install.sh --clipboard                # Super + V
./install.sh --clipboard=ctrl+alt+h     # keys of your choice
./install.sh --no-clipboard             # only the shortcuts
```

To change the keys later, run `./clipboard.sh ctrl+alt+h`. CopyQ stores what you copy, which can include passwords.

Emergency: press Backspace + Esc + Enter together to stop keyd and restore the normal keyboard.

## Requirements

systemd, and apt or pacman. Written for Linux Mint 22.3. The key mappings were checked by simulation with the keyd 2.5.0 engine; other distributions are untested.

If a mouse misbehaves, it may be announcing itself as a keyboard. Find its id with `sudo keyd.rvaiya monitor` (or `sudo keyd monitor`) and add `-id` to the `[ids]` section of `shortcuts.conf`.
