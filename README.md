# aigent

This repo contains the skills and instructions that help me not hate computers when I need to interact with agents.

## Installation

Run `bash install.sh` to install instructions, skills, and configuration. Requires `jq`.

MCP configuration is merged into `~/.copilot/mcp-config.json`:

- `mcp-config.json` contains shared servers: Sentry and Datadog.
- `mcp-config.local.json` contains Slack and is merged after the shared configuration, except when `CODESPACES=true`.

GitHub Codespaces sets `CODESPACES=true`. When the variable is unset or has another value, including `false`, the installer includes
local configuration.
The installer does not identify a specific physical machine.

Existing configuration entries are preserved. In a Codespace where Slack was already installed, remove only `mcpServers.slack` from
`~/.copilot/mcp-config.json` if Slack remains after rerunning the installer. Check whether the destination is a symlink first: if so, replace the
symlink with a copy of the linked file before editing, to avoid changing repository source files. Preserve all other configuration entries.
The installer does not manage Slack plugins or change OAuth authorization.

## Tests

Run `bash tests/install_test.sh`. Tests use temporary homes and repository fixtures without changing your Copilot configuration.