# Third-party components

This repository ships **no third-party code**. It contains a procedure document. The one
component below is installed by its own official installer, straight from its upstream
repository. Nothing is vendored, mirrored, or re-hosted here.

## claude-statusline

- Upstream: https://github.com/dr-jun/claude-statusline
- License: MIT
- What it installs: a status line renderer (`awesome-statusline.ps1` on Windows, a shell
  script on macOS/Linux) into your Claude Code config directory, and the `statusLine` key
  in `settings.json`. Skipped when a `statusLine` is already configured.
- Invoked by this repo with the `s` size preset:
  - Windows: `$src = irm https://raw.githubusercontent.com/dr-jun/claude-statusline/main/install.ps1; & ([scriptblock]::Create($src.TrimStart([char]0xFEFF))) s`
  - macOS/Linux: `install.sh` from the same repository, run as `bash install.sh s --statusline` in a
    scratch config directory. The renderer is then copied into your config directory. See Step 2 of
    [`prompts/bootstrap.md`](prompts/bootstrap.md).
