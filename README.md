# aigent

This repo contains the skills and instructions that help me not hate computers when I need to interact with agents.

## Installation

Run `bash install.sh` to install instructions, skills, and configuration. Requires `jq`.

MCP configuration is merged into `~/.copilot/mcp-config.json`:

- `mcp-config.json` contains shared servers: Sentry and Datadog.
- `mcp-config.local.json` contains Slack and native Azure MCP, and is merged outside Codespaces.
- `mcp-config.codespaces.json` contains Azure MCP launched through `npx`, and is merged when `CODESPACES=true`.

GitHub Codespaces sets `CODESPACES=true`. When the variable is unset or has another value, including `false`, the installer includes
local configuration.
The installer does not identify a specific physical machine.

Existing configuration entries are preserved. In a Codespace where Slack was already installed, remove only `mcpServers.slack` from
`~/.copilot/mcp-config.json` if Slack remains after rerunning the installer. Check whether the destination is a symlink first: if so, replace the
symlink with a copy of the linked file before editing, to avoid changing repository source files. Preserve all other configuration entries.
The installer does not manage Slack plugins or change OAuth authorization.

## Azure Data Explorer

Both environments use Microsoft's [Azure MCP Server](https://github.com/microsoft/mcp/tree/main/servers/Azure.Mcp.Server),
restricted to read-only Kusto tools. Neither setup requires Python or Azure CLI.

Outside Codespaces, `install.sh` reuses a working `azmcp` on `PATH` or in `~/.local/bin`. Otherwise, it downloads the native
`4.0.0-beta.9` release, verifies its pinned SHA256, and installs under `~/.local/share/azure-mcp` with a symlink in `~/.local/bin`.
Automatic installation supports macOS and Linux (including musl), on x64 and ARM64. Downloading requires `curl`, `unzip`, and either
`sha256sum` or `shasum`. An invalid existing binary stops installation rather than being overwritten.
Linux native installation also requires `ldd` to distinguish glibc and musl.
The installed MCP config uses an absolute executable path, so `~/.local/bin` does not need to be on `PATH`.

In Codespaces, Node.js/npm must provide `npx`. The server runs with `npx -y @azure/mcp@latest`; no native download is performed by `install.sh`.

For local authentication, install Azure Developer CLI (`azd`) separately and run `azd auth login` to sign in through your browser.
The local configuration selects only `AzureDeveloperCliCredential`, without falling back to Python-based Azure CLI.
It explicitly sets `AZURE_MCP_ONLY_USE_BROKER_CREDENTIAL=false` to override broker-only mode in previously merged user configs.
`install.sh` installs the MCP binary but does not install `azd` or perform sign-in. Codespaces authentication is unchanged.
See Microsoft's [authentication guide](https://github.com/microsoft/mcp/blob/main/docs/Authentication.md).

Provide the cluster URI and database when asking for queries. Azure MCP does not use Fabric RTI's `KUSTO_SERVICE_URI` or
`KUSTO_SERVICE_DEFAULT_DB` as automatic defaults. When migrating, replace the `fabric-rti-mcp` entry in your user config with
`azure-data-explorer`; merging configuration alone preserves the old Python server.

## Tests

Run `bash tests/install_test.sh`. Tests use temporary homes and repository fixtures without changing your Copilot configuration.
Platform/download tests stub external tools and do not download releases or authenticate.