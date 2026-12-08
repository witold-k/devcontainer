#!/usr/bin/env bash
# Embedded Linux, image creation and Yocto-adjacent utilities.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends \
  genext2fs mtd-utils dcfldd genimage mkosi createrepo-c \
  debootstrap fdisk dosfstools mtools device-tree-compiler \
  qemu-user-binfmt srecord
