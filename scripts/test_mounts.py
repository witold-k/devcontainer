import tempfile
import unittest
from pathlib import Path
from run import directories, unsafe_system_destination

class MountTests(unittest.TestCase):
    def test_system_destinations(self):
        for path in ("/opt/cide", "/opt/cide/include", "/opt/rust-extra", "/data/ai/llm"):
            with self.subTest(path=path):
                self.assertFalse(unsafe_system_destination(Path(path)))
        for path in ("/", "/opt", "/opt/rust", "/opt/rust/bin", "/opt/lean",
                     "/opt/pipx", "/opt/python-extra", "/opt/neovim", "/opt/setup",
                     "/usr/local/cuda", "/etc", "/run/devcontainer"):
            with self.subTest(path=path):
                self.assertTrue(unsafe_system_destination(Path(path)))

    def test_paths(self):
        with tempfile.TemporaryDirectory() as root:
            base = Path(root)
            home = base / "home"
            home.mkdir()
            project = home / "workspace"
            reference = home / "reference with spaces"
            state = home / ".local/share/devcontainer"
            project.mkdir()
            reference.mkdir()
            self.assertEqual(directories(project, [reference], home, state), (project, [reference]))
            self.assertEqual(directories(project, [], home, state), (project, []))
            for extra in (project, home, project / "missing", reference / "missing"):
                with self.assertRaises((ValueError, OSError)):
                    directories(project, [extra], home, state)
            with self.assertRaises(ValueError):
                directories(project, [reference, reference], home, state)

if __name__ == "__main__":
    unittest.main()
