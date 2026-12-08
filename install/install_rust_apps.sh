#!/usr/bin/env bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
set -euo pipefail

export RUSTUP_HOME=/opt/rust CARGO_HOME=/opt/rust
export PATH="$CARGO_HOME/bin:$PATH"

export PATH="/usr/bin:$PATH"

# pijul requires the system libsodium development library.
apt-get update
apt-get install -y --no-install-recommends libsodium-dev

$RUSTUP_HOME/bin/cargo install cargo-c cargo-jvm cargo-cache cargo-workspaces cargo-expand cargo-bloat sccache cargo-update cargo-llvm-cov
$RUSTUP_HOME/bin/cargo install just git-delta git-workspace sd fd-find ripgrep awk-rs sed-rs
$RUSTUP_HOME/bin/cargo install viu --features=sixel
$RUSTUP_HOME/bin/cargo install zellij broot
$RUSTUP_HOME/bin/cargo install cachepot
$RUSTUP_HOME/bin/cargo install skim
$RUSTUP_HOME/bin/cargo install yazi-build # --version 0.2.5
$RUSTUP_HOME/bin/cargo install pijul --version "~1.0.0-beta"
$RUSTUP_HOME/bin/cargo install diesel_cli --no-default-features --features sqlite
$RUSTUP_HOME/bin/cargo install --git https://github.com/harpocrates/wasm2jar.git wasm2jar-bin wast2jar-bin
$RUSTUP_HOME/bin/cargo install frawk --no-default-features --features "allow_avx2"

$RUSTUP_HOME/bin/cargo cache -a

