#!/usr/bin/env bash
# Install or update Claude Code for the unprivileged sandbox user.
set -euo pipefail
if [[ "$(id -u)" -eq 0 ]]; then
  echo "Run as the sandbox user, not root." >&2
  exit 1
fi
: "${HOME:?HOME must be set}"
command -v node >/dev/null || { echo "Node.js is missing." >&2; exit 1; }
command -v npm >/dev/null || { echo "npm is missing." >&2; exit 1; }
prefix="$HOME/.local"
mkdir -p "$prefix" "$HOME/.npm"
export npm_config_cache="$HOME/.npm"
npm install --prefix "$prefix" --no-audit --no-fund @anthropic-ai/claude-code@latest
[[ -x "$prefix/bin/claude" ]] || {
  echo "Claude executable not found: $prefix/bin/claude" >&2
  exit 1
}
"$prefix/bin/claude" --version
echo "Claude Code installed in $prefix. Start with: claude"
