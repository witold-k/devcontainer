set positional-arguments

default:
    @just --list

build cuda_version="13.5":
    time podman build --build-arg CUDA_VERSION={{cuda_version}} -f Containerfile -t devcontainer-combined:latest .

dev *projects:
    python3 scripts/run.py dev "$@"

agent *projects:
    python3 scripts/run.py agent "$@"

offline *projects:
    python3 scripts/run.py offline "$@"

gpu *projects:
    python3 scripts/run.py gpu "$@"

cuda-smoke-test project=".":
    python3 scripts/cuda-smoke-test.py "{{project}}"

gpu-gui *projects:
    python3 scripts/run.py gpu-gui "$@"

# For arbitrary argument lists use scripts/run.py directly.
exec project command="true":
    python3 scripts/run.py dev "{{project}}" -- bash -lc "{{command}}"

smoke-test project=".":
    python3 scripts/smoke-test.py "{{project}}"

mount-smoke-test:
    python3 scripts/mount-smoke-test.py

check:
    python3 -m compileall -q scripts
    python3 -m unittest discover -s scripts -p "test_*.py"
    for file in install/*.sh; do bash -n "$file" || exit; done
    @echo "Shell syntax OK"

codex-update project=".":
    python3 scripts/run.py agent {{quote(project)}} -- install-codex

codex +projects:
    python3 scripts/codex.py start "$@"

codex-resume +projects:
    python3 scripts/codex.py resume "$@"

codex-exec project prompt:
    python3 scripts/codex.py exec {{quote(project)}} {{quote(prompt)}}

codex-login project:
    python3 scripts/codex.py login {{quote(project)}}

codex-status project:
    python3 scripts/codex.py status {{quote(project)}}

codex-logout project:
    python3 scripts/codex.py logout {{quote(project)}}

codex-gpu +projects:
    python3 scripts/codex.py gpu "$@"

opencode-update project=".":
    python3 scripts/run.py agent {{quote(project)}} -- install-opencode

opencode *args:
    python3 scripts/opencode.py dispatch "$@"

opencode-host *args:
    python3 scripts/opencode.py host "$@"

opencode-gpu +projects:
    python3 scripts/opencode.py gpu "$@"

opencode-resume +projects:
    python3 scripts/opencode.py resume "$@"

opencode-exec project prompt:
    python3 scripts/opencode.py exec {{quote(project)}} {{quote(prompt)}}

opencode-login project:
    python3 scripts/opencode.py login {{quote(project)}}

opencode-status project:
    python3 scripts/opencode.py status {{quote(project)}}

opencode-logout project:
    python3 scripts/opencode.py logout {{quote(project)}}
