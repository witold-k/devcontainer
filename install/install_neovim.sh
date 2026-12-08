#!/usr/bin/env bash
set -euo pipefail
arch="$(uname -m)"
case "$arch" in x86_64) suffix=linux-x86_64 ;; aarch64) suffix=linux-arm64 ;; *) echo "Unsupported Neovim architecture: $arch" >&2; exit 1 ;; esac
curl -fL --retry 3 "https://github.com/neovim/neovim/releases/latest/download/nvim-${suffix}.tar.gz" -o /tmp/nvim.tar.gz
mkdir -p /opt/neovim
tar -xzf /tmp/nvim.tar.gz --strip-components=1 -C /opt/neovim
ln -s /opt/neovim/bin/nvim /usr/local/bin/nvim
rm -f /tmp/nvim.tar.gz
