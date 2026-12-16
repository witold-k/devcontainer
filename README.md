# Combined development sandbox

Unified Podman development environment from `dev/` and `dockerbuildsystem/`.
Base image: **ubuntu:resolute**. No external `buildscripts` dependency.

## Commands

```sh
cd combined
just build
just check
just smoke-test /path/to/project
just exec /path/to/project 'cargo test'
just dev /path/to/project
just agent /path/to/dedicated-worktree
just offline /path/to/dedicated-worktree
just gpu /path/to/project
just gpu-gui /path/to/project
just cuda-smoke-test /path/to/project
```

The `dev` profile supports interactive development. The `agent` profile
uses a separate persistent home. The `offline` profile disables networking.
The `gpu` profile requires NVIDIA CDI on the Podman host.

## Dedicated Codex workspace

Run from the repository root after building the image:

```sh
just codex-login ~/codex-workspace
just codex-status ~/codex-workspace
just codex ~/codex-workspace
just codex-resume ~/codex-workspace
just codex-gpu ~/codex-workspace
just codex-exec ~/codex-workspace 'Inspect the workspace and run tests'
```

The launcher creates the workspace and a dedicated, unencrypted ED25519
keypair under its .ssh directory on first use. Register the printed public
key with GitHub before cloning private repositories. Verify GitHub's SSH
host fingerprint against its published fingerprints before accepting it.
Existing keypairs are preserved; incomplete pairs are rejected.

The workspace .ssh directory is mounted at the isolated agent HOME/.ssh.
Never put personal SSH keys in this workspace or commit its .ssh directory.
The agent can read the private key and use its GitHub permissions; use
least-privilege credentials and revoke them when no longer needed.

Codex is installed on demand into the persistent agent home. Use `just codex-login ~/codex-workspace` for the initial browser sign-in.
Only this login target uses host networking so the browser can reach the
OAuth loopback callback on port 1455. It temporarily exposes host-local
network services to the login container; normal agent sessions retain
network isolation. `just codex-logout ~/codex-workspace` removes the
shared login. No image rebuild is needed for launcher-only changes. The workspace and global Codex AGENTS.md
are initialized from this repository's rules if absent, without replacing
existing instructions. These rules are advisory, not technical Git access
controls. Codex retains its default sandbox and approval settings.

The `codex-gpu` target uses the same persistent agent home and workspace
with NVIDIA CDI GPU access (`nvidia.com/gpu=all`). It retains normal
network isolation and requires the same host CDI setup as `just gpu`.
GPU mode explicitly uses `--sandbox danger-full-access --ask-for-approval never`
to avoid interrupting autonomous runs for command approvals.
The internal Codex sandbox hides NVIDIA device nodes; disabling it in GPU
mode restores CUDA access. The normal Codex launcher is unchanged.
Rootless Podman remains active, but Codex can access all container-visible
files, including agent credentials and the workspace SSH key. Command approvals are disabled in GPU mode; Podman isolation and
least-privilege agent credentials remain essential.
A manual launch with these flags passed nvidia-smi and a CUDA vector-add
numerical test on an RTX 5080. The updated recipe still needs a smoke test.

OpenCode GPU mode already uses the same agent-gpu Podman profile without
Codex-specific sandbox flags. No permission changes are made to OpenCode.
Its CLI-level GPU execution remains unverified until a provider is configured.
To check the shared container GPU path without provider authentication:

```bash
python3 scripts/run.py agent-gpu ~/codex-workspace -- nvidia-smi
python3 scripts/run.py agent-gpu ~/codex-workspace -- ./cuda-check/vector_add
```

The second command requires the previously compiled CUDA test program.

The agent profile uses a writable persistent HOME/.cargo for dependencies
while the installed Rust toolchains remain under /opt/rust.
Containers are removed on exit; workspace, SSH keys and agent home persist.
The agent home (including Codex login and session history) is shared across
workspaces. No direct connection from ChatGPT to the local container is
provided by these targets.

## OpenCode workspace

OpenCode 2 uses the same agent HOME, SSH keys, Cargo cache and workspace
as Codex, but maintains its own provider credentials and session history.
After rebuilding the image to update the OpenCode installer:

```sh
just opencode-login ~/codex-workspace
just opencode-status ~/codex-workspace
just opencode ~/codex-workspace
just opencode-resume ~/codex-workspace
just opencode-gpu ~/codex-workspace
just opencode-exec ~/codex-workspace 'Inspect the workspace and run tests'
just opencode-logout ~/codex-workspace
```

The login target opens the provider picker with temporary host networking
for OAuth callbacks. Select your provider and its supported authentication
method. OpenCode does not automatically reuse Codex credentials or guarantee
access through a ChatGPT subscription. Normal, GPU and execution modes
retain network isolation. Logout opens the account picker. The status
target lists saved provider accounts, not their live token validity.

Global OpenCode instructions are initialized in
`~/.config/opencode/AGENTS.md` (or XDG_CONFIG_HOME) without overwriting
existing instructions. Both launchers share the workspace initializer.
Do not run both agents against the same checkout concurrently.

## Optional coding agents

Inside the container, install either or both CLI tools without root privileges:

```sh
install-codex
codex
install-opencode
opencode
install-claude
claude
```

Codex and Claude Code use npm and install into `$HOME/.local/bin`.
OpenCode 2 uses its official installer at https://opencode.ai/v2/install
and installs into `$HOME/.opencode/bin`. Both directories are on PATH.
Re-running an installer updates its CLI. OpenCode does not modify shell
startup files. Its installer downloads the matching platform package
directly, without running npm.
In OpenCode, use `/connect` to configure your preferred model provider.
No provider API keys are bundled into the image. None of these agents is installed
during image build.

The dev and agent profiles have **separate persistent homes**, so each profile
needs its own installation and authentication. Authentication stays in the
selected sandbox home, not the container image.

## Installer isolation

Codex and OpenCode installers refuse execution unless Podman container
metadata, the managed launcher marker and a mounted HOME are present.
Symlinked installation directories and overlapping workspace/HOME state
are rejected. Both launchers select their explicit sandbox HOME binary.
These checks prevent accidental host installation; they are not a security
boundary against malicious code inside a writable workspace.

## Safety and limitations

Use a **dedicated Git worktree** as the agent workspace. A writable bind mount
is not a security boundary: the agent can modify all mounted files. The launcher
does not create or validate worktrees. Agent network access is enabled for
authentication and dependencies; offline disables it. Never mount host SSH
keys, Podman sockets, or your entire home directory into an agent container.

`dev/` and `dockerbuildsystem/` are retained unchanged for reference.
This first consolidated image includes general language toolchains, but
specialized external compiler, CIDE, BitBake and SSH tunnel workflows still
need separate migration and verification. They have intentionally not been
silently replaced with incompatible defaults.

No `podman system prune` is run automatically. No Git commits, pushes,
merges or pull requests are initiated by the sandbox scripts.

## Installation scripts

All installer scripts follow the `install_<domain>.sh` naming convention,
matching the original modular project. The `Containerfile` executes the
system installers explicitly in dependency order:

```text
install/
├── install_base.sh
├── install_compiler.sh
├── install_compress.sh
├── install_tui_tools.sh
├── install_embedded.sh
├── install_python.sh
├── install_java.sh
├── install_go.sh
├── install_nodejs.sh
├── install_lua.sh
├── install_tools.sh
├── install_rust.sh
├── install_neovim.sh
├── install_codex.sh
├── install_opencode.sh
└── install_claude.sh
```

`install_codex.sh`, `install_opencode.sh` and `install_claude.sh` are copied into the image
but run **only on demand** as the unprivileged container user. This keeps
credentials and npm installations in the persistent home, outside the image.

## Lua toolchain

`install/install_lua.sh` preserves the expanded Lua setup from the original
`dockerbuildsystem/install_lua.sh`: **Lua 5.1 and 5.4**, both development
headers, LuaRocks and modules for SQLite, filesystem, OS integration, libuv,
paths, Penlight, TOML, YAML, JSON, templates, POSIX and xxHash.
Modules are installed separately for both Lua versions.

The original installer referenced an external HTTP rock repository for
`xxhash`. The consolidated script first tries the default LuaRocks
repositories and only permits the historical HTTP fallback if the build
explicitly sets `LUA_XXHASH_FALLBACK=1`. A missing rock fails the build
instead of silently producing an incomplete toolchain.

## Python toolchain

`install/install_python.sh` includes the broader package set from the
original build container: NumPy, SciPy, pandas, Matplotlib, pytest, GitPython,
GitLab, SSH/Paramiko, serial devices, PyVISA, Zeroconf, Tk, configuration
parsers and YAML/TOML support.

Distribution packages are installed with apt. Conan is installed using
`pipx`, while additional PyPI libraries (GitPython, ruamel.yaml, semver,
pybind11, PyGithub, rich and their dependencies) are installed in
`/opt/python-extra` rather than modifying the system Python environment.
For those extra libraries, use `/opt/python-extra/bin/python` or create a
project-specific virtual environment. `pip install --break-system-packages`
is intentionally not used. The previous Conda script only downloaded an
old Anaconda installer; Conda is not installed automatically.

## Kernel-related tooling

`install/install_kernel_related.sh` restores the original kernel/U-Boot/UEFI
build dependencies, including `uuid-dev`, `libgnutls28-dev` and
`lsb-release`. It additionally installs ELF/DWARF and kernel-module
development tools. These are **userspace build dependencies**; installing
them does not grant a container access to host kernel modules.

### Migration audit: still outstanding

Compared with `dev/` and `dockerbuildsystem/`, further utilities remain
to be migrated or intentionally excluded:

- Network/remote: mosh, autossh, diagnostics, SSH server
- Optional/legacy: external CIDE/compiler toolchains,
  Conda and SSH reverse tunnels

Legacy GTKGLExt/PangoX and libtinfo5 are intentionally excluded.
This inventory is not a guarantee of package availability; the combined image
has been built and its general smoke test has passed.

## Host-identical workspace paths

The launcher bind-mounts the selected project directory at **the same
absolute path** inside the container, rather than under `/workspace`.
It also sets that path as the working directory. This preserves source
filenames in absolute compiler diagnostics, debugger output and build logs
for tools invoked from the host.

For example, `just dev /home/alice/src/app` makes
`/home/alice/src/app` the workspace path both on the host and inside
the container. Only the selected project subtree is mounted; parent
directories and other host paths are **not** automatically available.
The sandbox HOME uses the same absolute path as the host, but its contents
come from a separate persistent sandbox directory, not the host HOME.

## Host identity and identical HOME

The launcher requires a standard host home path `/home/$USER` and preserves
it inside the container. A rootless Podman `--userns=keep-id` mapping keeps
the numeric UID/GID. `libnss-wrapper` provides the host login name and
home path to libc account lookups without modifying the container's
`/etc/passwd` or running a privileged entrypoint.

The host's real home directory is **not** mounted. Instead, a persistent
sandbox home is mounted at the same path, with separate storage for
`dev`/`gpu` and `agent`/`offline`. The selected workspace is mounted
at its identical absolute host path. Workspaces containing the entire host
home are rejected to prevent accidentally overriding the sandbox home.

The host account name must be a normal Unix login name. Other home layouts
(e.g. `/var/home/...`) are not supported by this launcher yet. This
identity setup does not expose host groups or their permissions beyond the
mapped primary GID.

## P0: execution and verification

`scripts/run.py dev /absolute/project -- cargo test` executes a command
noninteractively, preserving argument boundaries and the exit status. The
`just exec /absolute/project 'cargo test'` convenience target runs a
shell command. Prefer the script directly for complex quoting or argv.

`just smoke-test /absolute/project` starts the built image and checks
UID/GID, username, HOME, working directory, NSS account lookup, write
permissions, Rust toolchain access and common language executables.
It also launches the offline profile. Run `just build` first.

Rust's preinstalled toolchain and Cargo binaries live under `/opt/rust`.
Lean's elan installation lives under `/opt/lean`. The launcher adds both
`/opt/rust/bin` and `/opt/lean/bin` to `PATH` and preserves the corresponding
`RUSTUP_HOME`, `CARGO_HOME`, and `ELAN_HOME` values.
The shared toolchains are readable but **not writable** by the runtime user:
updates to the system toolchain require rebuilding the image. The smoke
test checks that ordinary users can execute `cargo`, `rustc`, and `rustup`.

## P1: migrated utilities

Separate installers now cover compression, TUI tools and embedded/image
creation. Compiler packages include `astyle`, `gperf` and `lcov`;
`grcov` is installed via Cargo;
Python packages include `python3-maturin` and `python3-pyqt5`.
`libsixel-dev` and `libncurses-dev` replace the legacy terminal
headers. The combined image has been built successfully on Ubuntu Resolute.

## CUDA, OpenGL and Vulkan

The image installs the **NVIDIA CUDA development toolkit** from NVIDIA's
Ubuntu 26.04 repository, including nvcc, and NCCL development libraries.
The CUDA version is a build argument (default: **13.5**):

```sh
just build 13.5
# or:
podman build --build-arg CUDA_VERSION=13.5 -f Containerfile -t devcontainer-combined:latest .
```

The image includes OpenGL/EGL/GLES and Vulkan headers, libraries, shader
compilers, validation layers and diagnostic utilities. GPU drivers, kernel
modules and NVIDIA CDI must be installed/configured **on the host**.
Never install NVIDIA kernel drivers or run driver purge, nouveau blacklist
or initramfs commands inside this image.

```sh
just gpu /path/to/project       # NVIDIA compute / headless GPU
just gpu-gui /path/to/project   # NVIDIA GPU + Wayland display socket
```

The GPU profiles require NVIDIA CDI support (e.g. `nvidia.com/gpu=all`).
The graphical profile passes only the selected Wayland socket, not the
whole host runtime directory. It requires a Wayland session and an
accessible `$XDG_RUNTIME_DIR/$WAYLAND_DISPLAY`. X11 is not configured.
OpenGL/Vulkan runtime behavior depends on host graphics drivers and CDI
integration; package installation alone does not guarantee acceleration.
The launcher includes `/usr/local/cuda/bin` in `PATH`, so `nvcc` is
available directly in the GPU profile. NVIDIA devices are exposed through CDI;
`/dev/dri` is intentionally not mounted because it caused a permission error
with rootless Podman on the tested host.

### Verified tests (RTX 5080, NVIDIA driver 595.99.02)

The combined image was built successfully and `just smoke-test` passed,
including the offline profile. The GPU profile launched successfully and
`nvidia-smi` detected the RTX 5080. CUDA Toolkit 13.5.37 was verified with
`nvcc --version`.

Run the CUDA kernel smoke test from the `combined/` directory:

```sh
just cuda-smoke-test
# or with an explicit workspace:
just cuda-smoke-test /path/to/project
```

The test compiles a minimal CUDA kernel using `nvcc -arch=native`, runs it on
the GPU, copies the result back, and checks `41 + 1 = 42`. It **passed** on
the RTX 5080 despite `nvidia-smi` reporting CUDA 13.2 as the driver-supported
version. This verifies the tested kernel, not universal CUDA 13.5 compatibility.

`gpu-gui`, OpenGL and Vulkan runtime acceleration have **not yet been tested**.
Use `vulkaninfo --summary` and appropriate OpenGL diagnostics in `gpu-gui`
to investigate graphics support.

The Rust installer also includes `zellij`, `broot`, `cachepot` and
`viu` (with Sixel support), migrated from the older host installation.
`cross` is intentionally omitted because nested container execution
needs additional runtime integration.

## Additional read-only directories

Host launchers in `scripts/` use Python 3 (standard library only).
The first directory retains its existing workspace initialization and writable
mount. Additional existing directories are mounted read-only at their resolved
absolute host paths; they are not initialized or modified by the launcher.

```sh
just codex-gpu ~/codex-workspace ~/src/reference ~/docs
just opencode ~/codex-workspace ~/src/reference
just dev ~/src/project ~/src/reference
python3 scripts/run.py dev ~/src/project ~/src/reference -- cargo test
python3 scripts/codex.py exec ~/codex-workspace ~/src/reference -- 'Inspect reference'
````

Overlapping reference mounts, workspace overlaps and sensitive state destinations
are rejected. Use `--` before command arguments when invoking the Python
launchers directly. Installer scripts under `install/` are unchanged.
Run `just check` for syntax and mount validation tests.

### Integration checks

Run `just mount-smoke-test` against the built image to verify writable primary
workspace, host-identical paths and actual EROFS errors on two read-only
references (including spaces in their names). Temporary test directories are
removed automatically. `just smoke-test` checks the installed toolchains;
Lean stable is installed and verified during image build. Rebuild with
`just build` after changing the Lean installer, then run `just smoke-test`.
`just cuda-smoke-test` checks GPU kernel execution independently.

Additional read-only directories under `/opt` (for example `/opt/cide`) are
supported, except `/opt` itself and container-owned installations (`rust`,
`lean`, `pipx`, `python-extra`, `neovim`, `setup`). System and agent-state
mount protections remain in place.

### OpenCode with a host-local model

From the repository directory, run:

```sh
just opencode-host run --model local/local "Write a hello world in Rust."
```

This uses the current directory as the writable agent workspace and explicitly enables Podman host networking, so localhost refers to the host. This reduces network isolation and exposes host-local network services to the agent. The normal `just opencode run ...` command retains default networking. Existing workspace-based OpenCode commands remain supported.

If present, the regular file `~/.config/opencode/opencode.json` is mounted read-only at the same path for OpenCode sessions. Symlinked configurations are resolved on the host and their regular-file targets are mounted read-only. Other host configuration files and API-key files are not mounted automatically. Ensure the configured URL and port match your running model server.

`just opencode-gpu <workspace>` also enables host networking, alongside NVIDIA GPU access, so existing OpenCode GPU wrappers can reach localhost model servers. This exposes host-local network services; Codex GPU networking is unchanged.
