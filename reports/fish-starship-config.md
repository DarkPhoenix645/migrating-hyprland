# Fish Shell & Starship Prompt Configuration Report

## Fish Shell

- Config directory: `~/.config/fish/`
- Key files: `config.fish`, `fish_plugins`, `fish_variables`, `conf.d/`, `functions/`
- Plugins: `fisher`, `nvm.fish`
- Custom scripts: notifications, SSH key management, MANPAGER, PATH, etc.
- Migration: Copy all files, review auto-generated files, ensure dependencies (`fisher`, `nvm.fish`, `keychain`, `bat`, `done`)

## Starship Prompt

- Config file: `~/.config/starship.toml`
- Multi-line, colorized, symbol-rich prompt
- Migration: Copy as-is, ensure `starship` binary is installed
