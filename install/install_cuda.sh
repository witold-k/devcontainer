#!/usr/bin/env bash
# NVIDIA CUDA user-space development toolkit; NVIDIA kernel drivers belong on host.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive
[[ "$(dpkg --print-architecture)" == amd64 ]] || { echo "CUDA toolkit supports amd64 only" >&2; exit 1; }
version="${CUDA_VERSION:?CUDA_VERSION must be set by Containerfile}"
[[ "$version" =~ ^[0-9]+\.[0-9]+$ ]] || { echo "Invalid CUDA_VERSION: $version (expected major.minor)" >&2; exit 2; }
package_version="${version//./-}"
keyring=cuda-keyring_1.1-1_all.deb
tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
curl -fsSL --retry 3 "https://developer.download.nvidia.com/compute/cuda/repos/ubuntu2604/x86_64/$keyring" -o "$tmp/$keyring"
dpkg -i "$tmp/$keyring"
apt-get update
# The toolkit metapackage includes the compiler and development libraries.
# Do not install 'cuda' or 'cuda-drivers': they can pull in host driver packages.
apt-get install -y --no-install-recommends "cuda-toolkit-$package_version" libnccl2 libnccl-dev
test -x "/usr/local/cuda-$version/bin/nvcc"
"/usr/local/cuda-$version/bin/nvcc" --version
ln -sfn "cuda-$version" /usr/local/cuda
apt-get clean
rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb
