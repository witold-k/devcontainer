#!/usr/bin/env bash
# Install or update OpenAI Codex CLI for the current unprivileged user.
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
command -v node >/dev/null || { echo "Node.js is missing (install nodejs)." >&2; exit 1; }
command -v npm >/dev/null || { echo "npm is missing (install npm)." >&2; exit 1; }

prefix="$HOME/.local"
mkdir -p "$prefix" "$HOME/.npm"
export npm_config_cache="$HOME/.npm"
npm install --global --prefix "$prefix" --no-audit --no-fund @openai/codex@latest

if [[ ! -x "$prefix/bin/codex" ]]; then
  echo "Codex executable not found at $prefix/bin/codex" >&2
  exit 1
fi

"$prefix/bin/codex" --version
echo "Codex installed in $prefix (persistent sandbox home)."
echo "Start with: codex"
echo "Then sign in with your ChatGPT account."
