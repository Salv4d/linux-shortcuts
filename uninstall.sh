#!/usr/bin/env bash
# Disables the shortcuts and restores the previous keyd configuration, if any.
set -euo pipefail
TARGET="/etc/keyd/default.conf"
if [ -e "$TARGET.before-shortcuts" ]; then
  sudo mv "$TARGET.before-shortcuts" "$TARGET"
  sudo systemctl restart keyd
  echo "Previous keyd configuration restored."
else
  sudo systemctl disable --now keyd
  sudo rm -f "$TARGET"
  echo "Shortcuts removed. To remove the program too: sudo apt remove keyd"
fi

# Clipboard history (only if clipboard.sh set it up).
AUTOSTART="${XDG_CONFIG_HOME:-$HOME/.config}/autostart/copyq.desktop"
if grep -qs '^X-Linux-Shortcuts=true' "$AUTOSTART"; then
  rm -f "$AUTOSTART"
  copyq eval "setCommands(commands().filter(function (c) { return c.name != 'linux-shortcuts: clipboard history'; }))" >/dev/null 2>&1 || true
  case "${XDG_CURRENT_DESKTOP:-}" in
    *Cinnamon*) "$(dirname "${BASH_SOURCE[0]}")/cinnamon-keybinding.py" remove ;;
  esac
  echo "Clipboard shortcut removed. To remove CopyQ too: sudo apt remove copyq"
fi
