#!/usr/bin/env bash
# Final image cleanup; keep installed toolchains and executable artifacts intact.
set -euo pipefail

# Package metadata and downloaded archives are not needed at runtime.
apt-get clean
rm -rf /var/lib/apt/lists/* /var/cache/apt/archives/*.deb

# Python package download caches (do not touch virtual environments).
rm -rf /root/.cache/pip /root/.cache/pipx /opt/pipx/.cache

# Rust build/download caches; retain installed binaries and rustup toolchains.
rm -rf /opt/rust/registry/cache /opt/rust/registry/src /opt/rust/git/checkouts /opt/rust/git/db
rm -rf /root/.cargo/registry/cache /root/.cargo/registry/src /root/.cargo/git

# Go/npm download caches; retain actual installations.
rm -rf /root/go/pkg/mod/cache /root/.cache/go-build /root/.npm/_cacache

# Temporary source trees and installation scripts.
rm -rf /tmp/* /var/tmp/* /opt/setup
