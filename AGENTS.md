# Repository and agent safety rules

- Work only in an explicitly provided workspace, preferably a dedicated Git worktree.
- Never commit to master or main.
- Never create or merge a pull request without explicit user permission.
- Never commit or push without explicit user permission.
- Do not use destructive Git commands (reset --hard, clean -xdf, force push).
- Do not inspect host credentials, SSH keys, or unrelated directories.
- Ask before changing container permissions, mounting sockets, or accessing secrets.
- Prefer reproducible builds and run tests before reporting completion.
