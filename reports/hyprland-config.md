# Hyprland Configuration Report

## Overview

- Modular config in `~/.config/hypr/` (core: `hyprland/`, user: `custom/`)
- Main entry: `hyprland.conf` (sources all modules)
- Custom scripts: `hyprland/scripts/`
- User overrides: `custom/`

## Migration Steps

1. Copy entire `~/.config/hypr/` directory to new system.
2. Ensure all referenced scripts and binaries are installed (quickshell, qs, hyprctl, wl-paste, etc.).
3. Review and migrate user-specific files in `custom/`.
4. Test all keybindings, gestures, and scripts after migration.

## Dependencies

- Hyprland
- jq, wl-clipboard, fuzzel, grim, slurp, curl, awk, bash

## Notes

- No symlinks or alternate dotfile directories detected.
- All configs are directly editable and customized.
- Structure matches upstream: https://github.com/end-4/dots-hyprland
