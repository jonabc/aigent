#!/usr/bin/env bash

set -euo pipefail

resolve_path() {
  local path="$1"
  local directory
  local link

  while [[ -L "$path" ]]; do
    directory="$(cd -P "$(dirname "$path")" && pwd)"
    link="$(readlink "$path")"

    if [[ "$link" = /* ]]; then
      path="$link"
    else
      path="$directory/$link"
    fi
  done

  directory="$(dirname "$path")"
  [[ -d "$directory" ]] || return 1

  directory="$(cd -P "$directory" && pwd)"
  printf '%s/%s\n' "$directory" "$(basename "$path")"
}

script_path="${BASH_SOURCE[0]}"
script_path="$(resolve_path "$script_path")"
repo_root="$(cd -P "$(dirname "$script_path")" && pwd)"

source_instructions="$repo_root/instructions"
source_skills="$repo_root/skills"
target_instructions="$HOME/.copilot/instructions"
target_skills="$HOME/.copilot/skills"

for source_directory in "$source_instructions" "$source_skills"; do
  if [[ ! -d "$source_directory" ]]; then
    printf 'Required source directory does not exist: %s\n' "$source_directory" >&2
    exit 1
  fi
done

if ! command -v jq > /dev/null; then
  printf 'jq is required to merge JSON config files\n' >&2
  exit 1
fi

azure_mcp_command=""
if [[ "${CODESPACES:-}" == "true" ]]; then
  if ! command -v npx > /dev/null; then
    printf 'npx is required to run Azure MCP in Codespaces\n' >&2
    exit 1
  fi
else
  azure_mcp_command="$(bash "$repo_root/scripts/install-azure-mcp.sh")"
fi

mkdir -p "$target_instructions" "$target_skills"

created=0
skipped=0
declined=0

symlink_points_to_source() {
  local source="$1"
  local target="$2"
  local resolved_source
  local resolved_target

  [[ -L "$target" ]] || return 1

  resolved_source="$(resolve_path "$source")" || return 1
  resolved_target="$(resolve_path "$target")" || return 1

  [[ "$resolved_target" == "$resolved_source" ]]
}

confirm_overwrite() {
  local source="$1"
  local target="$2"
  local response

  printf 'Target already exists and does not link to this repository:\n'
  printf '  target: %s\n' "$target"
  printf '  source: %s\n' "$source"
  printf 'Overwrite it? [y/N] '

  IFS= read -r response
  [[ "$response" =~ ^[Yy]([Ee][Ss])?$ ]]
}

remove_target() {
  local target="$1"

  if [[ -L "$target" || ! -d "$target" ]]; then
    rm -f "$target"
  else
    rm -rf "$target"
  fi
}

install_link() {
  local source="$1"
  local target="$2"

  if symlink_points_to_source "$source" "$target"; then
    printf 'Skipped existing link: %s\n' "$target"
    skipped="$((skipped + 1))"
    return
  fi

  if [[ -e "$target" || -L "$target" ]]; then
    if ! confirm_overwrite "$source" "$target"; then
      printf 'Skipped existing target: %s\n' "$target"
      declined="$((declined + 1))"
      return
    fi

    remove_target "$target"
  fi

  ln -s "$source" "$target"
  printf 'Created link: %s -> %s\n' "$target" "$source"
  created="$((created + 1))"
}

strip_comments() {
  local file="$1"
  sed -e '/^[[:space:]]*\/\//d' "$file"
}

merge_json() {
  local source="$1"
  local target="$2"
  local merged

  if [[ ! -f "$source" ]]; then
    printf 'Required source file does not exist: %s\n' "$source" >&2
    exit 1
  fi

  if symlink_points_to_source "$source" "$target"; then
    printf 'Skipped existing link: %s\n' "$target"
    return
  fi

  if [[ ! -e "$target" && ! -L "$target" ]]; then
    ln -s "$source" "$target"
    printf 'Created link: %s -> %s\n' "$target" "$source"
    return
  fi

  merged="$(mktemp "$target.XXXXXX")"
  if ! jq -s '.[0] * .[1]' <(strip_comments "$target") <(strip_comments "$source") > "$merged"; then
    rm -f "$merged"
    printf 'Failed to merge %s into %s\n' "$source" "$target" >&2
    exit 1
  fi

  mv "$merged" "$target"
  printf 'Merged %s into %s\n' "$source" "$target"
}

set_azure_mcp_command() {
  local target="$1"
  local merged

  merged="$(mktemp "$target.XXXXXX")"
  if ! strip_comments "$target" | jq --arg command "$azure_mcp_command" \
    '.mcpServers["azure-data-explorer"].command = $command' > "$merged"; then
    rm -f "$merged"
    printf 'Failed to configure the native Azure MCP command\n' >&2
    exit 1
  fi

  mv "$merged" "$target"
}

shopt -s nullglob

for source in "$source_instructions"/*; do
  [[ -f "$source" ]] || continue
  install_link "$source" "$target_instructions/$(basename "$source")"
done

for source in "$source_skills"/*; do
  [[ -d "$source" ]] || continue
  install_link "$source" "$target_skills/$(basename "$source")"
done

merge_json "$repo_root/mcp-config.json" "$HOME/.copilot/mcp-config.json"
if [[ "${CODESPACES:-}" == "true" ]]; then
  merge_json "$repo_root/mcp-config.codespaces.json" "$HOME/.copilot/mcp-config.json"
else
  merge_json "$repo_root/mcp-config.local.json" "$HOME/.copilot/mcp-config.json"
  set_azure_mcp_command "$HOME/.copilot/mcp-config.json"
fi
merge_json "$repo_root/config.json" "$HOME/.copilot/config.json"

printf 'Finished: %d created, %d already linked, %d skipped by user.\n' \
  "$created" "$skipped" "$declined"