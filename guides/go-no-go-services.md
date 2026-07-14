# Go/No-Go List for Migration: Services, Apps, and Terminal Configs

This list categorizes all major services, applications, and terminal customizations from the current system. Use this as a checklist for migration to the new laptop. Each item is grouped logically and includes context for decision-making.

## Go (Carry Over)

### Core Desktop & Window Management

- Hyprland (all configs, scripts, and modular overrides)
- Quickshell (all QML, scripts, chat exports, and assets)
- Kitty (config, scripts, theme references)
- VS Code (settings, keybindings, extensions list)

### Shell & Prompt

- Fish shell (config, plugins, universal variables, notification scripts)
- Starship prompt (customized starship.toml)

### Boot & System Appearance

- GRUB (custom theme, backgrounds, logo, theme.txt)

### Music & Media

- Spotify (prefs)
- Spicetify (config, marketplace theme, custom apps)

### Utilities & Services

- Samba (smb.conf, user shares)
- CUPS (cupsd.conf, printer setup)

### Package Lists

- Pacman (explicitly installed packages)
- Flatpak (installed apps)
- Pip (Python packages)
- Cargo (Rust packages)
- NVM (Node.js versions)

## No-Go (Do Not Carry Over)

- GNOME/Garuda remnants not actively used
- Default/auto-generated fish theme/keybinding files unless customized
- Unused VS Code extensions or settings
- Unused Spicetify extensions (empty Extensions/)
- Unused CUPS PPDs (none present)
- Any system-level credentials or secrets (review manually)

## Review/Manual Decision

- /etc/samba/private/ (requires manual review for secrets)
- /etc/cups/printers.conf (requires manual review for printer definitions)
- Any configs/scripts with sensitive data
- Any additional dotfiles or scripts not covered above

---

**Instructions:**

- Use this list as a migration checklist.
- For each "Go" item, ensure all configs, scripts, and assets are copied and tested on the new system.
- For "No-Go" items, skip unless a specific need arises.
- For "Review" items, inspect manually before migrating.
