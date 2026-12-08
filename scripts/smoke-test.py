import os, pwd, sys, subprocess
from pathlib import Path
run = Path(__file__).with_name("run.py")
project = str(Path(sys.argv[1] if len(sys.argv)>1 else run.parent.parent).resolve())
result = subprocess.run([sys.executable, str(run), "dev", project, "--", "bash", "-euc", "\n  test \"$(whoami)\" = \"$1\"\n  test \"$(id -u)\" = \"$2\"\n  test \"$(id -g)\" = \"$3\"\n  test \"$HOME\" = \"$4\"\n  test \"$(pwd -P)\" = \"$5\"\n  test \"$(getent passwd \"$(id -u)\" | cut -d: -f1)\" = \"$1\"\n  test \"$(getent passwd \"$(id -u)\" | cut -d: -f6)\" = \"$4\"\n  test -w \"$HOME\"\n  test -w \"$PWD\"\n  test \"$CARGO_HOME\" = /opt/rust\n  test \"$RUSTUP_HOME\" = /opt/rust\n  test \"$ELAN_HOME\" = /opt/lean\n  test -x /opt/rust/bin/cargo\n  test -x /opt/lean/bin/elan\n  cargo --version\n  rustc --version\n  rustup show active-toolchain\n  elan --version\n  lean --version\n  gcc --version >/dev/null\n  clang --version >/dev/null\n  python3 --version\n  java -version\n  go version\n  node --version\n  lua -v\n  git --version\n  echo \"Smoke test passed\"\n", "_", pwd.getpwuid(os.getuid()).pw_name, str(os.getuid()), str(os.getgid()), str(Path(os.environ["HOME"]).resolve()), project])
if result.returncode:
    sys.exit(result.returncode if result.returncode > 0 else 128 - result.returncode)
result = subprocess.run([sys.executable, str(run), "offline", project, "--", "bash", "-euc", "test \"$(cat /sys/class/net/lo/operstate)\" = unknown || test -d /sys/class/net/lo"])
if result.returncode:
    sys.exit(result.returncode if result.returncode > 0 else 128 - result.returncode)
print("Offline profile launched successfully")
