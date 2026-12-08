#!/usr/bin/env bash
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
set -euo pipefail

export RUSTUP_HOME=/opt/rust CARGO_HOME=/opt/rust
export PATH="$CARGO_HOME/bin:$PATH"

mkdir -p "$RUSTUP_HOME" "$CARGO_HOME"

chmod -R a+rX $RUSTUP_HOME $CARGO_HOME
unset RUSTC_WRAPPER

if ! command -v rustup >/dev/null 2>&1; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs |
        sh -s -- -y --no-modify-path
else
    echo "### Rust already installed, upgrading ###"
    rustup update
fi

$RUSTUP_HOME/bin/rustup default stable
$RUSTUP_HOME/bin/rustup component add rustfmt clippy rust-docs llvm-tools-preview

