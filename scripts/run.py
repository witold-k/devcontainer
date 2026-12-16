#!/usr/bin/env python3
import os
import re
import pwd
import grp
import sys
from pathlib import Path

PROFILES = ("dev", "agent", "agent-login", "agent-host", "agent-gpu-host", "agent-gpu", "offline", "gpu", "gpu-gui")
AGENTS = ("agent", "agent-login", "agent-host", "agent-gpu-host", "agent-gpu")

def overlap(a, b):
    return a == b or a in b.parents or b in a.parents

# Keep container-owned installations protected without blocking unrelated /opt mounts.
PROTECTED_DESTINATIONS = tuple(map(Path, (
    "/etc", "/usr", "/bin", "/sbin", "/lib", "/lib64", "/run", "/dev",
    "/proc", "/sys", "/root", "/var", "/opt/rust", "/opt/lean",
    "/opt/pipx", "/opt/python-extra", "/opt/neovim", "/opt/setup",
)))

def unsafe_system_destination(path):
    return path == Path("/opt") or any(overlap(path, p) for p in PROTECTED_DESTINATIONS)

def directories(project, extras, home, state):
    project = Path(project).resolve()
    if not project.is_dir() or project == home or project in home.parents:
        raise ValueError(f"Invalid workspace: {project}")
    result = []
    for value in extras:
        path = Path(value).resolve(strict=True)
        if not path.is_dir() or any(overlap(path, p) for p in [project, state, *result]):
            raise ValueError(f"Invalid or overlapping read-only directory: {path}")
        if path == home or path in home.parents or home not in path.parents:
            # Outside HOME is allowed except container system destinations.
            if path == home or path in home.parents or unsafe_system_destination(path):
                raise ValueError(f"Unsafe read-only destination: {path}")
        if any(overlap(path, home / p) for p in (".ssh", ".codex", ".cargo", ".config", ".local", ".opencode")):
            raise ValueError(f"Read-only directory shadows agent state: {path}")
        if ":" in str(path):
            raise ValueError(f"Unsupported mount path: {path}")
        result.append(path)
    return project, result

def launch(profile, paths, command=(), interactive=False, *, opencode_config=False):
    uid, gid = os.getuid(), os.getgid()
    user = pwd.getpwuid(uid).pw_name
    home = Path(os.environ["HOME"]).resolve()
    if not re.fullmatch(r"[a-zA-Z_][a-zA-Z0-9_.-]*", user) or home != Path("/home") / user:
        raise ValueError(f"Unsupported host identity: {user}, {home}")
    state = (Path(os.environ.get("XDG_DATA_HOME") or home / ".local/share") / "devcontainer").resolve()
    project, extras = directories(paths[0], paths[1:], home, state)
    state.mkdir(parents=True, exist_ok=True)
    sandbox = state / ("agent-home" if profile in (*AGENTS, "offline") else "home")
    identity = state / "identity"
    for directory in (sandbox, identity):
        if directory.is_symlink():
            raise ValueError(f"Symlinked state directory: {directory}")
    if sandbox == home or sandbox in home.parents or overlap(project, sandbox):
        raise ValueError("Overlapping workspace or HOME state")
    sandbox.mkdir(exist_ok=True)
    identity.mkdir(exist_ok=True)
    identity.chmod(0o700)
    os.umask(0o077)
    passwd = identity / f"passwd-{uid}"
    group = identity / f"group-{gid}"
    passwd.write_text(f"root:x:0:0:root:/root:/bin/bash\n{user}:x:{uid}:{gid}:{user}:{home}:/bin/bash\n")
    group.write_text(f"root:x:0:\n{grp.getgrgid(gid).gr_name}:x:{gid}:\n")
    args = ["podman", "run", "--rm", "--init", "--userns=keep-id", "--user", f"{uid}:{gid}",
            "--security-opt=no-new-privileges", "--cap-drop=ALL", "--pids-limit=512"]
    env = dict(DEVCONTAINER_MANAGED="1", HOME=str(home), USER=user, LOGNAME=user,
               CARGO_HOME="/opt/rust", RUSTUP_HOME="/opt/rust", ELAN_HOME="/opt/lean",
               LAKE_HOME="/opt/lean/lake", PATH=f"{home}/.opencode/bin:{home}/.local/bin:/opt/rust/bin:/opt/lean/bin:/usr/local/cuda/bin:/usr/local/bin:/usr/bin:/bin",
               NSS_WRAPPER_PASSWD="/run/devcontainer/passwd", NSS_WRAPPER_GROUP="/run/devcontainer/group",
               LD_PRELOAD="/usr/local/lib/libnss_wrapper.so")
    mounts = [(passwd, "/run/devcontainer/passwd", "ro"), (group, "/run/devcontainer/group", "ro"),
              (sandbox, home, "rw"), (project, project, "rw")]
    mounts.extend((p, p, "ro") for p in extras)
    if profile == "offline":
        args.append("--network=none")
    if profile in ("gpu", "gpu-gui", "agent-gpu", "agent-gpu-host"):
        args.append("--device=nvidia.com/gpu=all")
    if profile == "gpu-gui":
        runtime = os.environ.get("XDG_RUNTIME_DIR") or f"/run/user/{uid}"
        display = os.environ.get("WAYLAND_DISPLAY") or "wayland-0"
        if "/" in display or display.startswith("."):
            raise ValueError("Invalid WAYLAND_DISPLAY")
        socket = Path(runtime) / display
        if not socket.is_socket():
            raise ValueError(f"Wayland socket missing: {socket}")
        env.update(XDG_RUNTIME_DIR=runtime, WAYLAND_DISPLAY=display)
        mounts.append((socket, socket, "rw"))
    if profile in ("agent-login", "agent-host", "agent-gpu-host"):
        args.append("--network=host")
    if profile in AGENTS:
        env["CODEX_HOME"] = str(home / ".codex")
        ssh = project / ".ssh"
        if ssh.is_dir() and not ssh.is_symlink():
            mounts.append((ssh, home / ".ssh", "rw"))
        (sandbox / ".cargo").mkdir(exist_ok=True)
        env["CARGO_HOME"] = str(home / ".cargo")
    if opencode_config:
        config = home / ".config/opencode/opencode.json"
        if config.exists() or config.is_symlink():
            source = config.resolve(strict=True)
            if not source.is_file() or ":" in str(source):
                raise ValueError(f"Unsafe OpenCode config: {config}")
            mounts.append((source, config, "ro"))
    for key, value in env.items():
        args.extend(["-e", f"{key}={value}"])
    for source, target, mode in mounts:
        args.extend(["-v", f"{source}:{target}:{mode}"])
    args.extend(["-w", str(project)])
    if interactive or not command:
        args.append("-it")
    args.append(os.environ.get("SANDBOX_IMAGE") or "devcontainer-combined:latest")
    args.extend(command or ["bash"])
    os.execvp(args[0], args)

def main():
    args = sys.argv[1:]
    profile = args.pop(0) if args else "dev"
    if profile not in PROFILES:
        raise ValueError(f"Unknown profile: {profile}")
    interactive = bool(args and args[0] == "--interactive")
    if interactive:
        args.pop(0)
    command = []
    if "--" in args:
        index = args.index("--")
        args, command = args[:index], args[index+1:]
        if not command:
            raise ValueError("Missing command after --")
    launch(profile, args or ["."], command, interactive)

if __name__ == "__main__":
    try:
        main()
    except (ValueError, OSError) as exc:
        sys.exit(str(exc))
