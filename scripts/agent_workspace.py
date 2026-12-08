import os
import shutil
import subprocess
from pathlib import Path

def initialize(value):
    project = Path(value)
    project.mkdir(parents=True, exist_ok=True)
    project = project.resolve()
    home = Path(os.environ["HOME"]).resolve()
    if project == home or project in home.parents:
        raise ValueError("Refusing unsafe workspace")
    os.umask(0o077)
    ssh = project / ".ssh"
    if ssh.is_symlink():
        raise ValueError("Refusing symlinked .ssh")
    ssh.mkdir(exist_ok=True)
    ssh.chmod(0o700)
    key, pub = ssh / "id_ed25519", ssh / "id_ed25519.pub"
    if key.is_symlink() or pub.is_symlink():
        raise ValueError("Refusing symlinked SSH key")
    if not key.exists() and not pub.exists():
        subprocess.run(["ssh-keygen", "-q", "-t", "ed25519", "-N", "", "-C", "agent-workspace", "-f", str(key)], check=True)
        print("Register this public key at https://github.com/settings/keys:", flush=True)
        print(pub.read_text(), flush=True)
    if not key.is_file() or not pub.is_file():
        raise ValueError("Incomplete SSH keypair")
    key.chmod(0o600)
    pub.chmod(0o644)
    rules = project / "AGENTS.md"
    if not rules.exists() and not rules.is_symlink():
        shutil.copyfile(Path(__file__).resolve().parent.parent / "AGENTS.md", rules)
    return project
