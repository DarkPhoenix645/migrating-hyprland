# Final Migration Summary: Arch + Hyprland Setup

## What to Set Up

### 1. Core Desktop & Window Management
- **Hyprland**: Modular configs, scripts, and user overrides from `~/.config/hypr/`
- **Quickshell**: QML modules, scripts, chat exports, and assets from `~/.config/quickshell/ii/`
- **Kitty**: Config, scripts, and theme references from `~/.config/kitty/`
- **VS Code**: Settings, keybindings, and extensions from `~/.config/Code/User/`

### 2. Shell & Prompt
- **Fish shell**: Config, plugins, universal variables, notification scripts from `~/.config/fish/`
- **Starship prompt**: Customized `starship.toml` from `~/.config/starship.toml`

### 3. Boot & System Appearance
- **GRUB**: Custom theme, backgrounds, logo, and theme.txt from `/etc/default/grub` and `/boot/grub/themes/nice-grub-theme/`

### 4. Music & Media
- **Spotify**: `prefs` file from `~/.config/spotify/`
- **Spicetify**: Config, marketplace theme, and custom apps from `~/.config/spicetify/`

### 5. Utilities & Services
- **Samba**: `smb.conf` from `/etc/samba/`
- **CUPS**: `cupsd.conf` from `/etc/cups/`

### 6. Package Lists
- **Pacman**: `assets/packages/pacman.txt`
- **Flatpak**: `assets/packages/flatpak.txt`
- **Pip**: `assets/packages/pip.txt`
- **Cargo**: `assets/packages/cargo.txt`
- **NVM**: `assets/packages/nvm.txt`

### 7. Garuda-Specific
- **garuda-inxi**: Only Garuda utility to consider carrying over (for system info)

---

## How to Set Up

1. **Install base Arch Linux** as per `archbook-setup.md`.
2. **Copy configs and assets** from this repo to the new system, preserving directory structure.
3. **Install required packages** using the lists in `assets/packages/`:
   - `sudo pacman -Syu $(cat assets/packages/pacman.txt)`
   - `flatpak install --user $(cat assets/packages/flatpak.txt)`
   - `pip install -r assets/packages/pip.txt`
   - Use `nvm` and `cargo` as needed for Node.js and Rust tools
4. **Set up Hyprland and Quickshell**:
   - Copy all configs from `assets/hyprland/` and `assets/quickshell/ii/`
   - Ensure dependencies (see reports) are installed
5. **Set up shell and prompt**:
   - Copy fish and starship configs
   - Install plugins and dependencies (`fisher`, `nvm.fish`, `starship`, etc.)
6. **Set up terminal and editor**:
   - Copy kitty and VS Code configs
   - Install required fonts and extensions
7. **Set up GRUB**:
   - Copy theme and update `/etc/default/grub`
   - Run `sudo grub-mkconfig -o /boot/grub/grub.cfg`
8. **Set up media and utilities**:
   - Copy Spotify and Spicetify configs
   - Reinstall Spicetify and reapply theme
   - Copy Samba and CUPS configs, review for secrets/printers
9. **Review Garuda-specific configs**:
   - Only `garuda-inxi` is marked for carry-over; others can be omitted

---

## Resources & References

- **Hyprland**: https://wiki.hyprland.org/
- **Quickshell**: https://github.com/illogical-impulse/quickshell (if public)
- **Kitty**: https://sw.kovidgoyal.net/kitty/
- **VS Code**: https://code.visualstudio.com/docs
- **Fish shell**: https://fishshell.com/docs/current/
- **Starship prompt**: https://starship.rs/guide/
- **GRUB**: https://wiki.archlinux.org/title/GRUB
- **Spotify**: https://www.spotify.com/download/linux/
- **Spicetify**: https://spicetify.app/docs/
- **Samba**: https://wiki.archlinux.org/title/Samba
- **CUPS**: https://wiki.archlinux.org/title/CUPS
- **garuda-inxi**: https://wiki.garudalinux.org/en/garuda-inxi

---

## Additional Notes
- Review all configs for secrets before migration.
- Test each service after setup.
- Refer to the detailed reports in the `reports/` directory for migration steps and dependencies.
- For any Garuda-specific features not carried over, seek Arch or upstream alternatives as needed.
