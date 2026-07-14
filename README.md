# Arch + Hyprland Migration Guide Repository

## Purpose

This repository is a comprehensive migration and setup guide for replicating a highly customized Arch Linux + Hyprland desktop environment. It is designed to help you:

- Reproduce your current system's look, feel, and functionality on any new machine
- Organize and preserve all relevant configs, scripts, and assets
- Provide a single, authoritative migration flow with supporting documentation

## How to Use This Repo

### 1. Start Here: The Unified Migration Guide

- **Follow:** `reports/final-migration-summary.md`
- This is the only document you need to follow for a complete migration after the base Arch install (see `archbook-setup.md`).
- All steps, references, and asset locations are described there.

### 2. Supporting Files & Structure

- **`archbook-setup.md`**: Step-by-step guide for initial Arch install and partitioning
- **`assets/`**: All configs, scripts, and resources, organized by service (e.g., `assets/hyprland/`, `assets/fish/`, etc.)
- **`assets/packages/`**: Package lists for pacman, flatpak, pip, cargo, nvm, etc.
- **`reports/`**: Detailed service-specific reports and migration notes
- **`guides/go-no-go-services.md`**: Checklist of what to carry over, skip, or review

### 3. Migration Flow

1. Complete the base Arch install using `archbook-setup.md`.
2. Follow `reports/final-migration-summary.md` for all further steps.
3. Use the assets and package lists as referenced in the migration summary.
4. Refer to detailed reports for troubleshooting or manual steps.

### 4. Updating & Extending

- Add new configs/scripts to the appropriate `assets/` subfolder.
- Update package lists as your environment evolves.
- Revise the migration summary and reports as needed for future setups.

## Security & Privacy

- **Sensitive data:** This repo is intended for configs and scripts only. Do not commit secrets, passwords, tokens, or private keys.
- **Manual review:** Always review configs for sensitive information before committing or sharing.

## License

Personal use only unless otherwise specified. Review individual configs/scripts for upstream licenses.

---

For any questions or to extend this guide, see the detailed reports or contact the repo maintainer.
