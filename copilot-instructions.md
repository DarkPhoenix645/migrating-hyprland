# Repository Instructions for migrating-hyprland

This repository contains migration guides and configuration documentation for Arch Linux + Hyprland setups. All agents working in this repository should follow these guidelines.

## Repository Structure

- `archbook-setup.md`: Base installation guide for new machines
- `known-sources.md`: Reference links and sources for configurations
- `reports/`: Generated configuration reports for specific services
- `assets/`: Configuration files, scripts, and resources
- `guides/`: Migration checklists and decision documents
- `glossary/`: Terminology and concepts
- `.github/`: Agent customizations and instructions

## Agent Workflow

1. **Always start by reading the instructions**: Check `.github/instructions/migration-guide.instructions.md` for specific guidelines
2. **Use SystemReporter for audits**: When exploring system configurations, use the `Sy5temRep0rt3r` agent
3. **Organize outputs properly**: Place reports in `reports/`, assets in `assets/`, guides in `guides/`
4. **Ask for clarification**: Never assume missing information - ask the user
5. **Update documents**: Keep all documentation current as configurations change

## Required Deliverables

When working on migration tasks, ensure you produce:

1. **Go/No-Go Lists**: Categorized service migration decisions with context
2. **Service Reports**: Comprehensive documentation for each service configuration
3. **Asset Organization**: Properly structured configuration files and resources
4. **Migration Steps**: Clear installation and configuration instructions

## Quality Standards

- All documentation should be human and agent readable
- Include both current state and migration instructions
- Note dependencies and prerequisites
- Highlight potential issues
- Test migration steps where possible
- Keep version information current

## Interaction Protocol

- Ask before making assumptions about configurations
- Request manual provision of files if SystemReporter cannot access them
- Validate gathered information with the user
- Update existing documents when new information is discovered
