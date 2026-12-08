#!/usr/bin/env bash
# Install or update OpenCode 2 using its official installer.
set -euo pipefail

if [[ ! -f /run/.containerenv || "${DEVCONTAINER_MANAGED:-}" != 1 ]] || ! mountpoint -q "$HOME"; then
  echo "Refusing installation outside the managed Podman container HOME." >&2
  exit 1
fi
for dir in "$HOME/.local" "$HOME/.local/bin" "$HOME/.local/lib" "$HOME/.local/lib/node_modules" "$HOME/.npm" "$HOME/.opencode" "$HOME/.opencode/bin"; do
  if [[ -L "$dir" ]]; then
    echo "Refusing symlinked installation directory: $dir" >&2
    exit 1
  fi
  if [[ -e "$dir" && "$(realpath -- "$dir")" != "$HOME/"* ]]; then
    echo "Refusing installation directory outside HOME: $dir" >&2
    exit 1
  fi
done
if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run this installer as the sandbox user, not root." >&2
  exit 1
fi
: "${HOME:?HOME must be set}"
installer="$(mktemp)"
trap 'rm -f -- "$installer"' EXIT
curl -fsSL --connect-timeout 15 --max-time 120 https://opencode.ai/v2/install -o "$installer"
bash "$installer" --no-modify-path
"$HOME/.opencode/bin/opencode" --version
echo "OpenCode installed in $HOME/.opencode/bin (persistent sandbox home)."
