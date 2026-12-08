#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends \
  mc htop ranger ncdu tig tmux hexedit rlwrap tree pv \
  libsixel-dev libncurses-dev most
# git-delta is installed by install_rust.sh.
