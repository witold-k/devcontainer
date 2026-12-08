#!/usr/bin/env bash
# Expanded Python toolchain migrated from dockerbuildsystem/install_python.sh.
set -euo pipefail
export DEBIAN_FRONTEND=noninteractive

# Ubuntu-managed libraries and integration packages.
apt-get install -y --no-install-recommends \
  python3 python3-dev python3-pip python3-venv python3-setuptools \
  python3-pytest python3-packaging python3-configobj \
  python3-git python3-gitlab python3-paramiko python3-passlib \
  python3-pyvisa python3-requests python3-scipy python3-serial \
  python3-numpy python3-pandas python3-matplotlib python3-tk \
  python3-toml python3-yaml python3-zeroconf python3-maturin python3-pyqt5 \
  pipx tk-dev tcl-dev

# Keep third-party packages separate from distribution-managed Python.
# pipx installs the Conan CLI in its own isolated environment.
export PIPX_HOME=/opt/pipx
export PIPX_BIN_DIR=/usr/local/bin
mkdir -p "$PIPX_HOME"
pipx install conan

# Libraries formerly installed using --break-system-packages live in a
# dedicated venv. Use /opt/python-extra/bin/python for these imports.
python3 -m venv /opt/python-extra
/opt/python-extra/bin/python -m pip install --no-cache-dir \
  gitpython requests ruamel.yaml semver setuptools pybind11 pygithub rich

python3 -c 'import numpy, pandas, scipy, matplotlib, requests, yaml'
/opt/python-extra/bin/python -c 'import git, ruamel.yaml, semver, pybind11, github, rich'
conan --version
