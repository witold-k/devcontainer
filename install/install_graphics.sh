#!/usr/bin/env bash
# OpenGL, EGL, GLES and Vulkan development dependencies.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
apt-get update
apt-get install -y --no-install-recommends \
  libgl-dev libegl-dev libgles-dev libglfw3-dev libglew-dev \
  libvulkan-dev vulkan-tools vulkan-validationlayers \
  glslang-tools spirv-tools mesa-utils
apt-get clean
rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb
