#!/usr/bin/env bash
set -euo pipefail

export ELAN_HOME=/opt/lean
export PATH="$ELAN_HOME/bin:$PATH"
export LAKE_HOME=$ELAN_HOME/lake

curl -sSf https://raw.githubusercontent.com/leanprover/elan/master/elan-init.sh | sh -s -- -y

# Install the default toolchain at build time, while ELAN_HOME is writable.
elan toolchain install stable
elan default stable
lean --version
lake --version
