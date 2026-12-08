#!/usr/bin/env bash
set -euo pipefail
apt-get install -y --no-install-recommends \
  build-essential gcc g++ clang llvm lldb gdb valgrind strace cppcheck \
  autoconf automake autopoint libtool libtool-bin pkg-config cmake meson ninja-build \
  bison flex ragel texinfo help2man astyle gperf lcov \
  libssl-dev libclang-dev libsqlite3-dev libyaml-dev libncurses-dev
