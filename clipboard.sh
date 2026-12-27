#!/usr/bin/env bash
# Optional: installs CopyQ (clipboard history) and binds a key of your choice to it.
# Usage: ./clipboard.sh [KEYS]    e.g. ./clipboard.sh ctrl+alt+h    (default: super+v)
# Run it again with other keys to change the shortcut.
set -euo pipefail

KEYS="${1:-super+v}"
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/copyq.desktop"

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }

[ "$(id -u)" -ne 0 ] || die "Run without sudo. The script asks for the password when needed."
KEYS="${KEYS,,}"
[[ "$KEYS" =~ ^((super|meta|ctrl|alt|shift)\+)+([a-z0-9]|f[0-9]{1,2}|insert|space)$ ]] \
  || die "Invalid keys: '$KEYS'. Use modifiers (super, ctrl, alt, shift) plus one key, e.g. ctrl+alt+h"
[ -n "${DISPLAY:-}" ] || die "Run this from a terminal inside your graphical session."
CINNAMON=""
case "${XDG_CURRENT_DESKTOP:-}" in *Cinnamon*) CINNAMON=1 ;; esac
if [ -z "$CINNAMON" ] && [ "${XDG_SESSION_TYPE:-}" = "wayland" ]; then
  die "CopyQ cannot register global shortcuts on Wayland. Bind the command 'copyq toggle' in your desktop's keyboard settings instead."
fi

say "Clipboard history: installing CopyQ"
if command -v copyq >/dev/null; then
  echo "Already installed."
elif command -v apt-get >/dev/null; then
  sudo apt-get install -y copyq
elif command -v pacman >/dev/null; then
  sudo pacman -S --needed --noconfirm copyq
else
  die "Install CopyQ manually (https://github.com/hluk/CopyQ) and run this again."
fi

say "Clipboard history: binding $KEYS"
copyq --start-server >/dev/null 2>&1 || true
ready=""
for _ in $(seq 20); do
  if copyq eval 'true' >/dev/null 2>&1; then ready=1; break; fi
  sleep 0.5
done
[ -n "$ready" ] || die "CopyQ did not start."
# In Cinnamon the desktop owns the shortcut: its menu also listens to Super and
# can keep a Super+key press from reaching CopyQ. Elsewhere CopyQ registers it.
# Qt calls the Super key "meta". Other CopyQ commands are kept.
copyq eval "
  var name = 'linux-shortcuts: clipboard history';
  var list = commands().filter(function (c) { return c.name != name; });
  if (!'$CINNAMON') list.push({ name: name, isGlobalShortcut: true, globalShortcuts: ['${KEYS//super/meta}'], cmd: 'copyq: toggle()' });
  setCommands(list);
" >/dev/null
if [ -n "$CINNAMON" ]; then
  "$HERE/cinnamon-keybinding.py" set "$KEYS"
fi

mkdir -p "$(dirname "$AUTOSTART")"
cat > "$AUTOSTART" <<'DESKTOP'
[Desktop Entry]
Type=Application
Name=CopyQ
Exec=copyq
Icon=copyq
Terminal=false
X-Linux-Shortcuts=true
DESKTOP
echo "Done: $KEYS opens the clipboard history. CopyQ starts at login."
echo "Note: it stores what you copy, which can include passwords."
