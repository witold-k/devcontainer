import os
import sys
from agent_workspace import initialize
from run import launch

BOOTSTRAP = """
import os, sys, shutil, subprocess
from pathlib import Path
agent = sys.argv[1]
home = Path.home()
if agent == "codex":
    config = Path(os.environ["CODEX_HOME"])
    binary = home / ".local/bin/codex"
else:
    config = Path(os.environ.get("XDG_CONFIG_HOME") or home / ".config") / "opencode"
    binary = home / ".opencode/bin/opencode"
config.mkdir(parents=True, exist_ok=True)
rules = config / "AGENTS.md"
if not rules.exists() and (agent == "codex" or not rules.is_symlink()):
    shutil.copyfile(Path.cwd() / "AGENTS.md", rules)
if not os.access(binary, os.X_OK):
    subprocess.run(["install-" + agent], check=True)
os.execv(binary, [str(binary), *sys.argv[2:]])
"""

def main(agent):
    args = sys.argv[1:]
    if agent == "opencode" and args and args[0] in ("dispatch", "host"):
        mode = args.pop(0)
        if mode == "host" or not args or args[0] == "run":
            try:
                project = initialize(".")
                launch("agent-host" if mode == "host" else "agent",
                       [project], ["python3", "-c", BOOTSTRAP, agent, *args],
                       not args, opencode_config=True)
            except (ValueError, OSError) as exc:
                sys.exit(str(exc))
            return
        args.insert(0, "start")
    if len(args) < 2:
        sys.exit("Usage: mode workspace [read-only directories...] [-- agent arguments]")
    mode = args.pop(0)
    if mode not in ("start", "resume", "exec", "login", "status", "logout", "gpu"):
        sys.exit("Unknown mode")
    options = []
    if "--" in args:
        i = args.index("--")
        args, options = args[:i], args[i+1:]
    elif mode in ("exec", "login", "status", "logout"):
        args, options = args[:1], args[1:]
    if not args:
        sys.exit("Workspace required")
    try:
        project = initialize(args[0])
        profile = {"gpu": "agent-gpu", "login": "agent-login"}.get(mode, "agent")
        if agent == "opencode" and mode == "gpu":
            profile = "agent-gpu-host"
        interactive = mode in ("start", "gpu", "resume", "login") or (agent == "opencode" and mode == "logout")
        if agent == "codex":
            commands = {
                "start": [],
                "gpu": ["--sandbox", "danger-full-access", "--ask-for-approval", "never"],
                "resume": ["resume", "--last"],
                "exec": ["exec", *options],
                "login": ["login"],
                "status": ["login", "status"],
                "logout": ["logout"]
            }
            if mode == "gpu":
                print("GPU mode: Codex internal sandbox and command approval prompts disabled; Podman isolation remains active.", file=sys.stderr)
        else:
            commands = {
                "start": [],
                "gpu": [],
                "resume": ["--continue"],
                "exec": ["run", *options],
                "login": ["auth", "login", *options],
                "status": ["auth", "list", *options],
                "logout": ["auth", "logout", *options]
            }
        kwargs = {"opencode_config": True} if agent == "opencode" else {}
        launch(profile, [project, *args[1:]], ["python3", "-c", BOOTSTRAP, agent, *commands[mode]], interactive, **kwargs)
    except (ValueError, OSError) as exc:
        sys.exit(str(exc))
