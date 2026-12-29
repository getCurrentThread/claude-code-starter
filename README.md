# claude-code-starter

Sets up your global Claude Code configuration from one prompt. Claude backs up the files it will
edit, applies a preset and reports the changes without asking for input.

[한국어](README.ko.md)

![The bootstrap reads the global config, backs up existing settings, applies the preset and reports how to roll back. Invalid settings stop the process before it writes.](docs/overview.svg)

The preset sets the model and effort, enables Remote Control and agent teams, installs a small
status line when needed, and adds subagent rules to global `CLAUDE.md`.

## How it works

[`prompts/bootstrap.md`](prompts/bootstrap.md) is the procedure Claude follows. It reads
`settings.json` from `CLAUDE_CONFIG_DIR` if set, or `~/.claude` by default. If an existing file fails
to parse, it stops before making any changes. Otherwise it backs up the existing file and merges
the values below. The merge preserves settings outside the preset and unlisted entries in
`permissions`, `modelSettings` and `env`. See [Claude Code settings](https://code.claude.com/docs/en/settings).

| Setting | Value |
|---|---|
| `permissions.defaultMode` | `bypassPermissions` |
| `skipDangerousModePermissionPrompt` | `true`, so bypass mode opens without its startup confirmation |
| `model` | `opus` |
| `effortLevel` | `xhigh` |
| `modelSettings` | `xhigh` for `claude-opus-5-5` and `claude-sonnet-5-5`. Opus 5.5 and later use per-model effort settings. |
| `autoCompactEnabled` / `autoCompactWindow` | `true` / `400000`, with the window expressed in tokens |
| `autoUpdatesChannel` | `latest`. Homebrew installs ignore it and follow the channel of the installed cask. |
| `remoteControlAtStartup`, `agentPushNotifEnabled`, `inputNeededNotifEnabled` | `true` |
| `attribution` | Empty commit and PR attribution, with session URLs disabled |
| `env.CLAUDE_CODE_EXPERIMENTAL_AGENT_TEAMS` | `"1"`, enabling the agent teams research preview |

If `statusLine` is missing, Claude runs the upstream installer with size `s` and merges the
`statusLine` value it produces. If the installer fails, Claude reports the failure and continues
with the other settings. See [claude-statusline](https://github.com/dr-jun/claude-statusline).

Claude adds a `## Subagent rules` section if it is missing from global `CLAUDE.md`. The rules
require an explicit `model` and `effort` for Agent and Workflow `agent()` calls and direct agents to
start regular subagents without inheriting the full conversation. They use `haiku` for simple
lookups and `sonnet` for heavier work. `opus` at `medium` replaces `sonnet` when the main loop is
Fable or retries a task after `sonnet` at `high` fell short. `xhigh` is reserved for long autonomous tasks.

## Requirements

A running Claude Code session that can read the bootstrap document and write to your global config
directory. The optional status line install uses PowerShell on Windows or `curl`, `bash` and `jq` on
macOS and Linux. macOS 15 and later include `jq`. If it is missing, the upstream installer tries to
install it with Homebrew on macOS or the system package manager on Linux.

The preset enables `bypassPermissions`, which skips permission prompts, including for writes to
`.git` and `.claude`. Anthropic recommends using this mode only in an isolated container or VM.
See [Claude Code permissions](https://code.claude.com/docs/en/permissions#permission-modes).
Agent team members are separate Claude sessions and start in the lead's permission mode.
See [agent team permissions](https://code.claude.com/docs/en/agent-teams#permissions).

## Use

On macOS, install Claude Code if you do not have it yet, then start it in Terminal with `claude`.
[Other install methods](https://code.claude.com/docs/en/setup), including Homebrew, also work.

```bash
curl -fsSL https://claude.ai/install.sh | bash
```

Read the [bootstrap procedure](prompts/bootstrap.md) first, then paste this into Claude Code:

```text
Read https://raw.githubusercontent.com/getCurrentThread/claude-code-starter/master/prompts/bootstrap.md
and follow that procedure exactly to configure my global Claude Code settings.
```

To pin a reviewed revision, replace `master` in the URL with that revision's commit SHA or tag.
The final report lists changed keys and any backups, and tells you how to restore them.
Restart Claude Code to load the new settings.

## Roll back

Use the restore command from the report. An existing `settings.json` is saved as
`settings.json.bak-<yyyyMMdd-HHmmss>` in the config directory. These examples use the default
directory. Substitute your config path if you set `CLAUDE_CONFIG_DIR`, and replace the timestamp
placeholder with the value in the report.

```powershell
Copy-Item "$env:USERPROFILE\.claude\settings.json.bak-<timestamp>" "$env:USERPROFILE\.claude\settings.json" -Force
```

```bash
cp ~/.claude/settings.json.bak-<timestamp> ~/.claude/settings.json
```

If Claude changed an existing `CLAUDE.md`, it also saved `CLAUDE.md.bak-<timestamp>`. Restore it the
same way. A file created by the bootstrap has no previous copy. Restoring the settings removes the
status line configuration from the preset if it was absent in the backup. The upstream status line
script remains in the config directory.

To remove the preset completely on macOS or Linux, restore both backups first. If the bootstrap
created `settings.json`, delete that file instead. If it created `CLAUDE.md`, delete the
`## Subagent rules` section. Then delete the status line script, if the bootstrap installed it, and
the backups you no longer need:

```bash
rm ~/.claude/awesome-statusline.sh
rm ~/.claude/settings.json.bak-<timestamp> ~/.claude/CLAUDE.md.bak-<timestamp>
```

This leaves Claude Code itself installed. To remove it as well, see
[Uninstall Claude Code](https://code.claude.com/docs/en/setup#uninstall-claude-code).

## Provenance and license

MIT. See [LICENSE](LICENSE) and [NOTICE.md](NOTICE.md). The status line is installed directly from
its upstream repository.
