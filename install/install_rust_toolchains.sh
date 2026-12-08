#!/usr/bin/env bash
set -euo pipefail

RUSTUP_HOME=/opt/rust
export RUSTUP_HOME

mkdir -p "$RUSTUP_HOME"

CARGO_HOME=/opt/rust
export CARGO_HOME
unset RUSTC_WRAPPER
if [ ! -x "$CARGO_HOME/bin/cargo" ];
then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y --no-modify-path || exit

    if [ ! -x "$CARGO_HOME/bin/cargo" ];
    then
        echo "### installation failed! ###"
        exit 1
    fi
fi

cross_targets="\
    aarch64-unknown-linux-gnu \
    arm-unknown-linux-gnueabihf \
    riscv64gc-unknown-linux-gnu \
    wasm32-unknown-unknown \
    wasm32-wasip2 \
    x86_64-unknown-linux-gnu \
"
for t in $cross_targets; do $RUSTUP_HOME/bin/rustup target add $t; done

