#!/usr/bin/env python3
"""Registers the clipboard history key as a Cinnamon custom shortcut.

Usage: cinnamon-keybinding.py set super+v | remove
Other custom shortcuts are kept.
"""
import sys

from gi.repository import Gio

PARENT = "org.cinnamon.desktop.keybindings"
SCHEMA = PARENT + ".custom-keybinding"
BASE = "/org/cinnamon/desktop/keybindings/custom-keybindings/"
NAME = "Clipboard history (linux-shortcuts)"
COMMAND = "copyq toggle"
DUMMY = "__dummy__"  # Cinnamon reloads custom shortcuts only when the list changes.
MODIFIERS = {"super": "<Super>", "meta": "<Super>", "ctrl": "<Control>", "alt": "<Alt>", "shift": "<Shift>"}


def entry_settings(entry):
    return Gio.Settings.new_with_path(SCHEMA, f"{BASE}{entry}/")


def accelerator(keys):
    *modifiers, key = keys.split("+")
    if key == "insert":
        key = "Insert"
    elif len(key) > 1 and key[0] == "f":
        key = key.upper()
    return "".join(MODIFIERS[m] for m in modifiers) + key


def main():
    action = sys.argv[1]
    parent = Gio.Settings.new(PARENT)
    entries = parent.get_strv("custom-list")
    ours = [e for e in entries if e != DUMMY and entry_settings(e).get_string("name") == NAME]

    if action == "set":
        if ours:
            entry = ours[0]
        else:
            number = 0
            while f"custom{number}" in entries:
                number += 1
            entry = f"custom{number}"
            entries.append(entry)
        settings = entry_settings(entry)
        settings.set_string("name", NAME)
        settings.set_string("command", COMMAND)
        settings.set_strv("binding", [accelerator(sys.argv[2])])
    elif ours:
        entries = [e for e in entries if e not in ours]
        for entry in ours:
            settings = entry_settings(entry)
            for key in ("name", "command", "binding"):
                settings.reset(key)
    else:
        return

    Gio.Settings.sync()
    if DUMMY in entries:
        entries.remove(DUMMY)
    else:
        entries.append(DUMMY)
    parent.set_strv("custom-list", entries)
    Gio.Settings.sync()


main()
