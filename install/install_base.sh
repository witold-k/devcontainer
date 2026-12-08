#!/usr/bin/env bash
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  ca-certificates curl wget git git-lfs git-annex subversion mercurial openssh-client \
  bash bash-completion sudo locales tzdata jq rsync unzip zip xz-utils zstd lz4 \
  gawk gettext patch make bc libnss-wrapper
locale-gen en_US.UTF-8
