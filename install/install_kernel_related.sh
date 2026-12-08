#!/usr/bin/env bash
# Kernel, U-Boot and UEFI/Secure Boot development dependencies.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get install -y --no-install-recommends \
  flex bison libssl-dev uuid-dev libgnutls28-dev bc \
  u-boot-tools lsb-release efitools sbsigntool \
  libelf-dev libdw-dev libudev-dev dwarves kmod
