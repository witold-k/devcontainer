import subprocess
import sys
import tempfile
from pathlib import Path

CHECK = """
import errno
import sys
from pathlib import Path

workspace, *references = map(Path, sys.argv[1:])
assert Path.cwd() == workspace
(workspace / "written.txt").write_text("workspace")
for i, reference in enumerate(references):
    assert (reference / "test.txt").read_text() == str(i)
    try:
        (reference / "write-test.txt").touch()
    except OSError as exc:
        if exc.errno != errno.EROFS:
            raise
    else:
        raise RuntimeError(f"Writable reference: {reference}")
    print(f"OK: {reference} is read-only")
"""

def main():
    run = Path(__file__).with_name("run.py")
    with tempfile.TemporaryDirectory(prefix="devcontainer-mount-") as root:
        base = Path(root).resolve()
        workspace = base / "workspace"
        references = [base / "reference 1", base / "reference 2"]
        for directory in [workspace, *references]:
            directory.mkdir()
        for i, reference in enumerate(references):
            (reference / "test.txt").write_text(str(i))
        paths = list(map(str, [workspace, *references]))
        result = subprocess.run([sys.executable, str(run), "dev", *paths,
                                 "--", "python3", "-c", CHECK, *paths])
        if result.returncode:
            return result.returncode if result.returncode > 0 else 128 - result.returncode
        assert (workspace / "written.txt").read_text() == "workspace"
        for i, reference in enumerate(references):
            assert (reference / "test.txt").read_text() == str(i)
            assert not (reference / "write-test.txt").exists()
        print("Mount smoke test passed")
        return 0

if __name__ == "__main__":
    sys.exit(main())
