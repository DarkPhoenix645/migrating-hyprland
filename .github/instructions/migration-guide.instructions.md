---
description: "Use when: working on the migrating-hyprland repository to create migration guides, system configuration reports, or asset organization for Arch Linux + Hyprland setup."
applyTo: "**"
---

# Migration Guide Repository Instructions

This repository is a migration guide for setting up Arch Linux with Hyprland on new machines, based on the current system configuration. When working in this repository, follow these guidelines:

## Repository Purpose
- Create comprehensive migration guides for future machine setups
- Document current system configuration for services, apps, and customizations
- Produce human and agent-readable reports for system configuration
- Organize assets and configuration files for easy transfer

## Agent Responsibilities
1. **Use SystemReporter Agent**: When exploring system configurations, use the `Sy5temRep0rt3r` agent for comprehensive read-only audits of Linux system configurations, services, and customizations.

2. **Produce Go/No-Go Lists**: Create categorized lists of services, apps, and terminal configs that should be carried over to new installations. Include relevant context and logical grouping.


3. **Organize Assets**: Place all relevant configuration files, scripts, and resources in the `assets/` directory. Each service or tool must have its own subfolder (e.g., `assets/hyprland/`, `assets/fish/`, `assets/vscode/`). Do not leave loose files in the root; always organize by service or logical grouping.

4. **Ask for Clarification**: If any information or asset is missing or unclear, agents must ask the user for clarification or manual provision—never assume or fabricate details.

5. **Maintain Package Lists**: Always maintain an up-to-date list of all installed packages and toolchains, including:
   - Pacman packages
   - Flatpak apps
   - NVM, Go, Rust, Python, and other dev toolchains
   - Any other package manager or system-level tool
   Store these lists in `assets/packages/` (e.g., `assets/packages/pacman.txt`, `assets/packages/flatpak.txt`, etc.) and update as changes are discovered.

## Output Structure
- **Reports**: Place in `reports/` directory with descriptive filenames (e.g., `reports/starship-config.md`)
- **Assets**: Place in `assets/` directory with subfolders for each service (e.g., `assets/hyprland/`, `assets/fish/`)
- **Go/No-Go Lists**: Place in `guides/` directory as `guides/go-no-go-services.md`
- **Templates**: Use existing templates in the repository if available

## File Conventions
- Use Markdown for all documentation
- Include code blocks with appropriate language tags for configuration files
- Add comments explaining non-obvious configuration choices
- Reference source locations of original configuration files
- Include installation/configuration steps for each service

## Quality Standards
- Reports should be comprehensive but concise
- Include both current state and migration instructions
- Note any dependencies or prerequisites
- Highlight potential issues or compatibility concerns
- Version information for packages and configurations
- Test migration steps where possible

## Interaction Protocol
- When unsure about a configuration detail, ask the user
- If SystemReporter cannot access a file, request manual provision
- Validate gathered information with the user before finalizing reports
- Update existing documents when new information is discovered