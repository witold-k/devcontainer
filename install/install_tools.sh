#!/usr/bin/env bash
set -euo pipefail
apt-get install -y --no-install-recommends \
  tmux htop ranger ncdu tree ripgrep fd-find fzf graphviz pandoc \
  cpio diffstat chrpath dosfstools mtools device-tree-compiler \
  u-boot-tools efitools sbsigntool qemu-user-binfmt skopeo
