#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temporary_root="$(mktemp -d)"
trap 'rm -rf "$temporary_root"' EXIT
jq_command="$(command -v jq)"

source_files=(install.sh config.json mcp-config.json)
for optional_source in mcp-config.local.json mcp-config.codespaces.json scripts/install-azure-mcp.sh; do
  if [[ -f "$repo_root/$optional_source" ]]; then
    source_files+=("$optional_source")
  fi
done

run_install() (
  export HOME="$case_root/home"
  export PATH="$fixture/bin"
  export MCP_TEST_BINARY="$case_root/native-azmcp"
  export MCP_TEST_DOWNLOAD_LOG="$case_root/downloads.log"
  if [[ "$environment" == unset ]]; then
    unset CODESPACES
  else
    export CODESPACES="$environment"
  fi

  bash "$fixture/install.sh" > "$case_root/install.log" 2>&1 || {
    cat "$case_root/install.log" >&2
    return 1
  }
)

assert_config() {
  local expression="$1"

  if ! jq -e "$expression" "$target" > /dev/null; then
    printf 'FAIL (%s, %s): %s\n' "$environment" "$destination" "$expression" >&2
    exit 1
  fi
}

prepare_destination() {
  case "$destination" in
    existing)
      jq -n '{customSetting: true, mcpServers: {
        custom: {command: "custom-server"},
        slack: {url: "https://example.test/existing-slack"}
      }}' > "$target"
      if [[ "$environment" != true ]]; then
        jq '.mcpServers["azure-data-explorer"].env = {
          AZURE_TOKEN_CREDENTIALS: "AzureCliCredential",
          AZURE_MCP_ONLY_USE_BROKER_CREDENTIAL: "true"
        }' "$target" > "$case_root/previous-auth.json"
        mv "$case_root/previous-auth.json" "$target"
      fi
      ;;
    symlink)
      ln -s "$fixture/mcp-config.json" "$target"
      ;;
  esac
}

assert_server_definitions() {
  local name
  local expected="$case_root/expected.json"

  cp "$repo_root/mcp-config.json" "$expected"
  if [[ "$environment" == true ]]; then
    assert_config '.mcpServers["azure-data-explorer"].command == "npx"'
    if [[ -f "$repo_root/mcp-config.codespaces.json" ]]; then
      jq -s '.[0] * .[1]' "$repo_root/mcp-config.json" "$repo_root/mcp-config.codespaces.json" > "$expected"
    fi
  else
    assert_config '.mcpServers["azure-data-explorer"].env.AZURE_TOKEN_CREDENTIALS == "AzureDeveloperCliCredential"'
    assert_config '.mcpServers["azure-data-explorer"].env.AZURE_MCP_ONLY_USE_BROKER_CREDENTIAL == "false"'
    jq -s '.[0] * .[1]' "$repo_root/mcp-config.json" "$repo_root/mcp-config.local.json" > "$expected"
    jq --arg command "$fixture/bin/azmcp" '.mcpServers["azure-data-explorer"].command = $command' \
      "$expected" > "$case_root/resolved.json"
    mv "$case_root/resolved.json" "$expected"
  fi

  assert_config '.mcpServers | has("azure-data-explorer")'
  for name in sentry datadog azure-data-explorer; do
    jq -e --arg name "$name" --slurpfile expected "$expected" \
      '.mcpServers[$name] == $expected[0].mcpServers[$name]' "$target" > /dev/null
  done

  if [[ "$environment" != true ]]; then
    assert_config '.mcpServers | has("slack")'
    jq -e --slurpfile expected "$expected" \
      '.mcpServers.slack == $expected[0].mcpServers.slack' "$target" > /dev/null
  elif [[ "$destination" == existing ]]; then
    assert_config '.mcpServers.slack == {"url":"https://example.test/existing-slack"}'
  else
    assert_config '.mcpServers | has("slack") | not'
  fi

  if [[ "$destination" == existing ]]; then
    assert_config '.customSetting == true and .mcpServers.custom == {"command":"custom-server"}'
  fi
}

write_fake_azmcp() {
  cat > "$1" <<'BINARY'
#!/usr/bin/env bash
[[ "$*" == --version ]] || exit 1
[[ "${MCP_TEST_FAILURE:-}" != broken-binary ]] || exit 1
printf '4.0.0-beta.9\n'
BINARY
  chmod u+x "$1"
}

prepare_fixture() {
  local source
  local utility

  mkdir -p "$fixture/instructions" "$fixture/skills" "$fixture/scripts" "$fixture/bin" "$(dirname "$target")"
  for source in "${source_files[@]}"; do
    cp "$repo_root/$source" "$fixture/$source"
  done
  ln -s "$jq_command" "$fixture/bin/jq"
  for utility in bash dirname basename readlink mkdir ln sed mktemp rm mv chmod cp cat; do
    ln -s "$(command -v "$utility")" "$fixture/bin/$utility"
  done
  write_fake_azmcp "$case_root/native-azmcp"
  printf '#!/usr/bin/env bash\nexit 0\n' > "$fixture/bin/npx"
  cat > "$fixture/bin/curl" <<'CURL'
#!/usr/bin/env bash
set -euo pipefail
[[ "${MCP_TEST_FAILURE:-}" != download ]] || exit 22
while [[ $# -gt 0 ]]; do
  case "$1" in
    --output) output="$2"; shift 2 ;;
    https:*) printf '%s\n' "$1" >> "$MCP_TEST_DOWNLOAD_LOG"; shift ;;
    *) shift ;;
  esac
done
printf 'test archive\n' > "$output"
CURL
  cat > "$fixture/bin/unzip" <<'UNZIP'
#!/usr/bin/env bash
set -euo pipefail
while [[ $# -gt 0 ]]; do
  if [[ "$1" == -d ]]; then destination="$2"; break; fi
  shift
done
mkdir -p "$destination"
cp "$MCP_TEST_BINARY" "$destination/azmcp"
UNZIP
  cat > "$fixture/bin/sha256sum" <<'CHECKSUM'
#!/usr/bin/env bash
cat > /dev/null
[[ "${MCP_TEST_FAILURE:-}" != checksum ]]
CHECKSUM
  cp "$fixture/bin/sha256sum" "$fixture/bin/shasum"
  cat > "$fixture/bin/uname" <<'UNAME'
#!/usr/bin/env bash
case "$1" in
  -s) printf '%s\n' "${MCP_TEST_OS:-Darwin}" ;;
  -m) printf '%s\n' "${MCP_TEST_ARCH:-arm64}" ;;
esac
UNAME
  cat > "$fixture/bin/ldd" <<'LDD'
#!/usr/bin/env bash
printf '%s\n' "${MCP_TEST_LIBC:-glibc}"
[[ "${MCP_TEST_LIBC:-}" != musl ]]
LDD
  chmod u+x "$fixture/bin/npx" "$fixture/bin/curl" "$fixture/bin/unzip" \
    "$fixture/bin/sha256sum" "$fixture/bin/shasum" "$fixture/bin/uname" "$fixture/bin/ldd"
}

run_case() {
  local environment="$1"
  local destination="$2"
  local case_root="$temporary_root/$environment-$destination"
  local fixture="$case_root/repo"
  local target="$case_root/home/.copilot/mcp-config.json"
  local source

  prepare_fixture
  if [[ "$environment" != true ]]; then
    write_fake_azmcp "$fixture/bin/azmcp"
  fi
  prepare_destination

  run_install
  assert_server_definitions
  jq -S . "$target" > "$case_root/first-install.json"
  run_install
  jq -S . "$target" > "$case_root/second-install.json"
  cmp "$case_root/first-install.json" "$case_root/second-install.json"

  for source in "${source_files[@]}"; do
    cmp "$repo_root/$source" "$fixture/$source"
  done
  cmp "$repo_root/config.json" "$case_root/home/.copilot/config.json"
  [[ ! -e "$case_root/downloads.log" ]]
  printf 'PASS: CODESPACES=%s, destination=%s\n' "$environment" "$destination"
}

run_runtime_case() {
  local name="$1"
  local environment=unset
  local case_root="$temporary_root/runtime-$name"
  local fixture="$case_root/repo"
  local target="$case_root/home/.copilot/mcp-config.json"
  local MCP_TEST_OS="$2"
  local MCP_TEST_ARCH="$3"
  local MCP_TEST_LIBC="$4"
  local MCP_TEST_FAILURE="${5:-}"
  local expected_error
  export MCP_TEST_OS MCP_TEST_ARCH MCP_TEST_LIBC MCP_TEST_FAILURE

  prepare_fixture
  if [[ "$MCP_TEST_FAILURE" == broken-binary ]]; then
    write_fake_azmcp "$fixture/bin/azmcp"
  elif [[ "$MCP_TEST_FAILURE" == missing-npx ]]; then
    environment=true
    rm "$fixture/bin/npx"
  elif [[ "$MCP_TEST_FAILURE" == missing-ldd ]]; then
    rm "$fixture/bin/ldd"
  fi

  if [[ -n "$MCP_TEST_FAILURE" ]]; then
    if run_install > "$case_root/failure.log" 2>&1; then
      printf 'FAIL: expected %s failure\n' "$name" >&2
      exit 1
    fi
    [[ ! -e "$target" && ! -L "$target" && ! -e "$case_root/home/.local/bin/azmcp" ]]
    case "$MCP_TEST_FAILURE" in
      unsupported) expected_error='Unsupported platform' ;;
      checksum) expected_error='SHA256 verification failed' ;;
      download) expected_error='Failed to download native Azure MCP' ;;
      broken-binary) expected_error='Existing Azure MCP executable failed validation' ;;
      missing-npx) expected_error='npx is required' ;;
      missing-ldd) expected_error='ldd is required' ;;
    esac
    grep -F "$expected_error" "$case_root/failure.log" > /dev/null
  else
    run_install
    [[ -x "$case_root/home/.local/bin/azmcp" ]]
    grep -F "Azure.Mcp.Server-$name.zip" "$case_root/downloads.log" > /dev/null
    jq -e --arg command "$case_root/home/.local/bin/azmcp" \
      '.mcpServers["azure-data-explorer"].command == $command' "$target" > /dev/null
    run_install
    [[ "$(wc -l < "$case_root/downloads.log" | tr -d ' ')" == 1 ]]
  fi
  printf 'PASS: runtime=%s\n' "$name"
}

run_transition_case() {
  local environment=unset
  local case_root="$temporary_root/environment-transition"
  local fixture="$case_root/repo"
  local target="$case_root/home/.copilot/mcp-config.json"

  prepare_fixture
  write_fake_azmcp "$fixture/bin/azmcp"
  run_install
  environment=true
  run_install
  assert_config '.mcpServers["azure-data-explorer"].command == "npx"'
  assert_config '.mcpServers["azure-data-explorer"].args | index("@azure/mcp@latest") != null'
  environment=false
  run_install
  jq -e --arg command "$fixture/bin/azmcp" \
    '.mcpServers["azure-data-explorer"].command == $command' "$target" > /dev/null
  [[ ! -e "$case_root/downloads.log" ]]
  printf 'PASS: switching between local and Codespaces overlays\n'
}

for environment in true unset false; do
  for destination in fresh existing symlink; do
    run_case "$environment" "$destination"
  done
done

run_transition_case
run_runtime_case osx-arm64 Darwin arm64 glibc
run_runtime_case osx-x64 Darwin x86_64 glibc
run_runtime_case linux-arm64 Linux aarch64 glibc
run_runtime_case linux-x64 Linux x86_64 glibc
run_runtime_case linux-musl-arm64 Linux aarch64 musl
run_runtime_case linux-musl-x64 Linux x86_64 musl
run_runtime_case unsupported-os FreeBSD x86_64 glibc unsupported
run_runtime_case unsupported-arch Linux riscv64 glibc unsupported
run_runtime_case checksum Darwin arm64 glibc checksum
run_runtime_case download Darwin arm64 glibc download
run_runtime_case broken-binary Darwin arm64 glibc broken-binary
run_runtime_case missing-npx Linux x86_64 glibc missing-npx
run_runtime_case missing-ldd Linux x86_64 musl missing-ldd
