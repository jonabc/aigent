#!/usr/bin/env bash

set -euo pipefail

for executable in "$(command -v azmcp || true)" "$HOME/.local/bin/azmcp"; do
  [[ -n "$executable" ]] || continue
  [[ -e "$executable" || -L "$executable" ]] || continue

  if [[ ! -x "$executable" ]] || ! "$executable" --version > /dev/null 2>&1; then
    printf 'Existing Azure MCP executable failed validation: %s\n' "$executable" >&2
    exit 1
  fi

  if [[ "$executable" != /* ]]; then
    executable="$PWD/$executable"
  fi
  printf '%s\n' "$executable"
  exit 0
done

case "$(uname -s)" in
  Darwin) platform=osx ;;
  Linux)
    if ! command -v ldd > /dev/null; then
      printf 'ldd is required to detect Linux libc for native Azure MCP installation\n' >&2
      exit 1
    fi
    platform=linux
    if [[ "$(ldd --version 2>&1 || true)" == *musl* ]]; then
      platform=linux-musl
    fi
    ;;
  *) printf 'Unsupported platform for native Azure MCP installation\n' >&2; exit 1 ;;
esac

case "$(uname -m)" in
  arm64|aarch64) platform="$platform-arm64" ;;
  x86_64|amd64) platform="$platform-x64" ;;
  *) printf 'Unsupported platform architecture for native Azure MCP installation\n' >&2; exit 1 ;;
esac

version=4.0.0-beta.9
case "$platform" in
  osx-arm64) checksum=200a2521e4d4c426d5c9fb977a15e9bbbe4f2cb178dca05ccef96cf1d785a56a ;;
  osx-x64) checksum=df001875f94a0f41af91e9be08ba52937711e2ed5f88d6899a5e2696fb39130e ;;
  linux-arm64) checksum=dfc25d23c9867a7751d1d403771df8027779b7f858c7554a1c97a47ac2273406 ;;
  linux-x64) checksum=d0ef8994e8bea832919fc3f6ff5a5078dfdcfa5d320366432004948e4d8bca74 ;;
  linux-musl-arm64) checksum=cb2817d62e6549b6e67c67e5ea41fd93258eb6e60d44e6dc479b7d8c135ba7f1 ;;
  linux-musl-x64) checksum=7a483ff0a89f516f98972e90398bea264bf422e7fa48290bd5fead6430bdedfb ;;
esac

install_root="$HOME/.local/share/azure-mcp"
install_directory="$install_root/$version-$platform"
executable="$install_directory/azmcp"

if [[ ! -e "$install_directory" && ! -L "$install_directory" ]]; then
  for dependency in curl unzip; do
    if ! command -v "$dependency" > /dev/null; then
      printf '%s is required to install native Azure MCP\n' "$dependency" >&2
      exit 1
    fi
  done

  if command -v sha256sum > /dev/null; then
    checksum_command=(sha256sum)
  elif command -v shasum > /dev/null; then
    checksum_command=(shasum -a 256)
  else
    printf 'sha256sum or shasum is required to verify native Azure MCP\n' >&2
    exit 1
  fi

  mkdir -p "$install_root"
  temporary_directory="$(mktemp -d "$install_root/.download.XXXXXX")"
  trap 'rm -rf "$temporary_directory"' EXIT
  archive="$temporary_directory/server.zip"
  url="https://github.com/microsoft/mcp/releases/download/Azure.Mcp.Server-$version/Azure.Mcp.Server-$platform.zip"

  printf 'Installing Azure MCP %s for %s\n' "$version" "$platform" >&2
  if ! curl --fail --location --silent --show-error --connect-timeout 15 --max-time 180 --output "$archive" "$url"; then
    printf 'Failed to download native Azure MCP\n' >&2
    exit 1
  fi
  if ! printf '%s  %s\n' "$checksum" "$archive" | "${checksum_command[@]}" -c - >&2; then
    printf 'SHA256 verification failed for native Azure MCP\n' >&2
    exit 1
  fi

  unzip -q "$archive" -d "$temporary_directory/extracted"
  chmod u+x "$temporary_directory/extracted/azmcp"
  "$temporary_directory/extracted/azmcp" --version >&2
  mv "$temporary_directory/extracted" "$install_directory"
fi

if [[ ! -x "$executable" ]] || ! "$executable" --version > /dev/null 2>&1; then
  printf 'Installed Azure MCP executable failed validation: %s\n' "$executable" >&2
  exit 1
fi

mkdir -p "$HOME/.local/bin"
ln -s "$executable" "$HOME/.local/bin/azmcp"
printf '%s\n' "$HOME/.local/bin/azmcp"
