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
