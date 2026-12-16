import unittest
from pathlib import Path
from unittest.mock import patch

import agent_launcher


class AgentLauncherTests(unittest.TestCase):
    def launch_agent(self, agent, mode, *options):
        workspace = Path("/workspace")
        with patch("sys.argv", ["launcher", mode, str(workspace), *options]), \
                patch.object(agent_launcher, "initialize", return_value=workspace), \
                patch.object(agent_launcher, "launch") as launch:
            agent_launcher.main(agent)
        profile, paths, command, interactive = launch.call_args.args
        self.assertEqual(launch.call_args.kwargs, {"opencode_config": True} if agent == "opencode" else {})
        self.assertEqual(paths, [workspace])
        self.assertEqual(command[:4], ["python3", "-c", agent_launcher.BOOTSTRAP, agent])
        return profile, command[4:], interactive

    def test_codex_gpu_disables_command_approvals(self):
        self.assertEqual(
            self.launch_agent("codex", "gpu"),
            ("agent-gpu", ["--sandbox", "danger-full-access", "--ask-for-approval", "never"], True),
        )

    def test_normal_codex_keeps_default_permissions(self):
        self.assertEqual(self.launch_agent("codex", "start"), ("agent", [], True))
        self.assertEqual(
            self.launch_agent("codex", "resume"), ("agent", ["resume", "--last"], True)
        )
        self.assertEqual(
            self.launch_agent("codex", "exec", "test prompt"),
            ("agent", ["exec", "test prompt"], False),
        )

    def test_direct_opencode(self):
        for mode, profile in (("dispatch", "agent"), ("host", "agent-host")):
            with patch("sys.argv", ["launcher", mode, "run", "--model", "local/local", "hello world"]), \
                    patch.object(agent_launcher, "initialize", return_value=Path("/workspace")) as init, \
                    patch.object(agent_launcher, "launch") as launch:
                agent_launcher.main("opencode")
            init.assert_called_once_with(".")
            self.assertEqual(launch.call_args.args[0], profile)
            self.assertEqual(launch.call_args.args[2][4:], ["run", "--model", "local/local", "hello world"])
            self.assertEqual(launch.call_args.kwargs, {"opencode_config": True})

    def test_opencode_gpu_uses_host_network(self):
        self.assertEqual(self.launch_agent("opencode", "gpu"), ("agent-gpu-host", [], True))


if __name__ == "__main__":
    unittest.main()
