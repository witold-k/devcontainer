#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends \
  lz4 xz-utils zip unzip bzip2 lbzip2 pbzip2 sharutils \
  gzip zstd
