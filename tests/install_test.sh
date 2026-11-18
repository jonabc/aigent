#!/usr/bin/env bash

set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
temporary_root="$(mktemp -d)"
trap 'rm -rf "$temporary_root"' EXIT

source_files=(install.sh config.json mcp-config.json)
if [[ -f "$repo_root/mcp-config.local.json" ]]; then
  source_files+=(mcp-config.local.json)
fi

run_install() (
  export HOME="$case_root/home"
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
  if [[ "$environment" != true && -f "$repo_root/mcp-config.local.json" ]]; then
    jq -s '.[0] * .[1]' "$repo_root/mcp-config.json" "$repo_root/mcp-config.local.json" > "$expected"
  fi

  for name in sentry datadog; do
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

run_case() {
  local environment="$1"
  local destination="$2"
  local case_root="$temporary_root/$environment-$destination"
  local fixture="$case_root/repo"
  local target="$case_root/home/.copilot/mcp-config.json"
  local source

  mkdir -p "$fixture/instructions" "$fixture/skills" "$(dirname "$target")"
  for source in "${source_files[@]}"; do
    cp "$repo_root/$source" "$fixture/$source"
  done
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
  printf 'PASS: CODESPACES=%s, destination=%s\n' "$environment" "$destination"
}

for environment in true unset false; do
  for destination in fresh existing symlink; do
    run_case "$environment" "$destination"
  done
done
