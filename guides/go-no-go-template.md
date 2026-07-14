# Go/No-Go Service Migration List

This document categorizes services, applications, and terminal configurations that should be carried over to new installations. Each entry includes migration priority, dependencies, and configuration notes.

## Categories

### System Services (High Priority)

| Service             | Go/No-Go | Priority | Dependencies | Configuration Location | Notes |
| ------------------- | -------- | -------- | ------------ | ---------------------- | ----- |
| _Add services here_ |          |          |              |                        |       |

### Desktop Environment & Window Manager

| Component  | Go/No-Go | Priority | Dependencies                | Configuration Location | Notes                                                 |
| ---------- | -------- | -------- | --------------------------- | ---------------------- | ----------------------------------------------------- |
| Hyprland   | Go       | High     | hyprland, hyprpaper, waybar | `~/.config/hypr/`      | Include custom keybindings, monitors, workspace rules |
| _Add more_ |          |          |                             |                        |                                                       |

### Terminal & Shell

| Component  | Go/No-Go | Priority | Dependencies | Configuration Location    | Notes                             |
| ---------- | -------- | -------- | ------------ | ------------------------- | --------------------------------- |
| Fish Shell | Go       | High     | fish, fisher | `~/.config/fish/`         | Include functions, aliases, theme |
| Starship   | Go       | High     | starship     | `~/.config/starship.toml` | Prompt configuration              |
| Kitty      | Go       | High     | kitty        | `~/.config/kitty/`        | Terminal emulator settings        |
| _Add more_ |          |          |              |                           |                                   |

### Applications

| Application | Go/No-Go | Priority | Dependencies       | Configuration Location                       | Notes                                  |
| ----------- | -------- | -------- | ------------------ | -------------------------------------------- | -------------------------------------- |
| VS Code     | Go       | High     | code, extensions   | `~/.config/Code/`                            | Settings, keybindings, extensions list |
| Spotify     | Go       | Medium   | spotify, spicetify | `~/.config/spotify/`, `~/.config/spicetify/` | Include spicetify themes and config    |
| _Add more_  |          |          |                    |                                              |                                        |

### Package Management

| Tool       | Go/No-Go | Priority | Dependencies        | Configuration Location | Notes                                |
| ---------- | -------- | -------- | ------------------- | ---------------------- | ------------------------------------ |
| Pacman     | Go       | High     | pacman, pacman.conf | `/etc/pacman.conf`     | Include custom repos, mirrors, hooks |
| AUR Helper | Go       | High     | yay/paru            | `~/.config/paru/`      | Configuration for AUR packages       |
| _Add more_ |          |          |                     |                        |                                      |

### System Utilities

| Utility    | Go/No-Go | Priority | Dependencies      | Configuration Location      | Notes                              |
| ---------- | -------- | -------- | ----------------- | --------------------------- | ---------------------------------- |
| SMB/CIFS   | Go       | Medium   | cifs-utils, samba | `/etc/fstab`, `/etc/samba/` | Network share configurations       |
| Printer    | Go       | Medium   | cups, hplip       | `/etc/cups/`                | Printer drivers and configurations |
| _Add more_ |          |          |                   |                             |                                    |

## Migration Priority Legend

- **High**: Essential for basic system functionality
- **Medium**: Important for productivity but can be temporarily missing
- **Low**: Nice-to-have features or personal preferences

## Decision Criteria

- **Go**: Service should be migrated with configuration
- **No-Go**: Service should not be migrated (deprecated, problematic, or replaced)
- **Conditional**: Migrate only if certain conditions are met

## Configuration Collection Checklist

For each "Go" service:

- [ ] Locate configuration files
- [ ] Document custom settings
- [ ] List required packages
- [ ] Note any system dependencies
- [ ] Include installation commands
- [ ] Test configuration on target system
- [ ] Document troubleshooting steps

## Template Usage

Copy this template for each service category and fill in the details based on SystemReporter findings.
