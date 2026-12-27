#!/usr/bin/env bash
# Installs keyd and the shortcuts from shortcuts.conf. Safe to run more than once.
# Usage: ./install.sh [--clipboard[=KEYS] | --no-clipboard]
#   (no option)        ask whether to set up the clipboard history
#   --clipboard        also install CopyQ and open its history with super+v
#   --clipboard=KEYS   same, with keys of your choice, e.g. --clipboard=ctrl+alt+h
#   --no-clipboard     only the shortcuts, without asking
set -euo pipefail

HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SOURCE="$HERE/shortcuts.conf"
TARGET="/etc/keyd/default.conf"

say() { printf '\n==> %s\n' "$*"; }
die() { printf '\nERROR: %s\n' "$*" >&2; exit 1; }
# Debian packages name the binary keyd.rvaiya.
find_keyd() { command -v keyd.rvaiya || command -v keyd; }

CLIPBOARD_KEYS=""
ASK_CLIPBOARD=1
for arg in "$@"; do
  case "$arg" in
    --clipboard) CLIPBOARD_KEYS="super+v"; ASK_CLIPBOARD="" ;;
    --clipboard=?*) CLIPBOARD_KEYS="${arg#--clipboard=}"; ASK_CLIPBOARD="" ;;
    --no-clipboard) CLIPBOARD_KEYS=""; ASK_CLIPBOARD="" ;;
    *) die "Unknown option: $arg. Usage: ./install.sh [--clipboard[=KEYS] | --no-clipboard]" ;;
  esac
done

[ "$(id -u)" -ne 0 ] || die "Run without sudo. The script asks for the password when needed."
[ -d /run/systemd/system ] || die "This script requires systemd."

# Ask only in a terminal, and only if the history is not set up yet.
if [ -n "$ASK_CLIPBOARD" ] && [ -t 0 ] \
  && ! grep -qs '^X-Linux-Shortcuts=true' "${XDG_CONFIG_HOME:-$HOME/.config}/autostart/copyq.desktop"; then
  read -rp "Set up clipboard history too? It installs CopyQ. [y/N] " answer
  if [[ "${answer,,}" =~ ^(y|yes|s|sim)$ ]]; then
    read -rp "Keys to open it [super+v]: " CLIPBOARD_KEYS
    CLIPBOARD_KEYS="${CLIPBOARD_KEYS:-super+v}"
  fi
fi

say "1/3 Installing keyd"
if find_keyd >/dev/null; then
  echo "Already installed."
elif command -v apt-get >/dev/null; then
  sudo apt-get update
  if ! apt-cache show keyd >/dev/null 2>&1; then
    # Not in the Ubuntu 24.04 archive: use the PPA linked by the keyd project.
    command -v add-apt-repository >/dev/null || sudo apt-get install -y software-properties-common
    sudo add-apt-repository -y ppa:keyd-team/ppa
    sudo apt-get update
  fi
  sudo apt-get install -y keyd
elif command -v pacman >/dev/null; then
  sudo pacman -S --needed --noconfirm keyd
else
  die "Install keyd manually (https://github.com/rvaiya/keyd) and run this again."
fi
find_keyd >/dev/null || die "keyd was not found after installation."

say "2/3 Copying the shortcuts"
if [ -e "$TARGET" ] && [ ! -e "$TARGET.before-shortcuts" ] && ! grep -q 'Installed as /etc/keyd/default.conf by install.sh' "$TARGET"; then
  sudo cp -p "$TARGET" "$TARGET.before-shortcuts"
  echo "Previous configuration saved to $TARGET.before-shortcuts"
fi
sudo install -Dm644 "$SOURCE" "$TARGET"

say "3/3 Activating"
sudo systemctl enable keyd
sudo systemctl restart keyd
sleep 1
systemctl is-active --quiet keyd || die "The service did not start. See: sudo journalctl -eu keyd"
# keyd skips invalid lines and keeps running, so errors only show in the log.
# Reads only the new process: stopping the old one logs a harmless "Failed".
pid="$(systemctl show -p MainPID --value keyd)"
if sudo journalctl "_PID=$pid" -b --no-pager | grep -iE 'error|failed'; then
  die "keyd rejected part of shortcuts.conf. See the lines above."
fi

say "Done. The shortcuts are active."
echo "Emergency: Backspace + Esc + Enter together stop keyd and restore the normal keyboard."

if [ -n "$CLIPBOARD_KEYS" ]; then
  "$HERE/clipboard.sh" "$CLIPBOARD_KEYS"
fi
