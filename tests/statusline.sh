#!/usr/bin/env bash
# Runs the macOS/Linux status line block from prompts/bootstrap.md in throwaway
# config directories. Needs network access and jq. Never touches the real ~/.claude.
set -euo pipefail

cd "$(dirname "$0")/.."
work="$(mktemp -d)"
trap 'rm -rf "$work"' EXIT
fail() { echo "FAIL: $*" >&2; exit 1; }

block="$(awk '/^## Step 2/ { step = 1 } /^## Step 3/ { exit }
  step && /^  ```$/ { code = 0 } code { print substr($0, 3) } step && /^  ```bash$/ { code = 1 }' prompts/bootstrap.md)"
[ -n "$block" ] || fail "no bash block in Step 2"

awk '/^```$/ { exit } code { print } /^```json$/ { code = 1 }' prompts/bootstrap.md |
  jq -e '.permissions.defaultMode' >/dev/null || fail "the settings block is not valid JSON"

payload='{"model":{"display_name":"TestModel"},"workspace":{"current_dir":"/"}}'
default_path='~/.claude/awesome-statusline.sh'

# run <shell> <home> <config dir, or empty for the default>: runs the block, prints its output
run() {
  if [ -n "$3" ]; then
    env -u TMUX HOME="$2" CLAUDE_CONFIG_DIR="$3" "$1" -c "$block" </dev/null
  else
    env -u TMUX -u CLAUDE_CONFIG_DIR HOME="$2" "$1" -c "$block" </dev/null
  fi
}
# The installer prints its messages before the JSON.
status_command() { sed -n '/^{$/,$p' | jq -er '.statusLine.command'; }
# renders <home> <status line command>: the command exits 0 and shows the model
renders() {
  local out
  out="$(printf '%s' "$payload" | HOME="$1" sh -c "$2")" && [[ "$out" == *TestModel* ]]
}

for shell in bash zsh; do
  command -v "$shell" >/dev/null || { echo "skip: no $shell"; continue; }
  home="$work/$shell/home"
  mkdir -p "$home/.claude" "$work/$shell/dotfiles"

  # Default directory, with settings.json symlinked from a dotfiles repository.
  settings="$work/$shell/dotfiles/settings.json"
  printf '{ "note": "한글", "env": { "KEEP": "1" } }\n' >"$settings"
  chmod 600 "$settings"
  cp -p "$settings" "$work/$shell/before.json"
  ln -s "$settings" "$home/.claude/settings.json"
  command="$(run "$shell" "$home" "" | status_command)" || fail "$shell: default directory"
  [ -L "$home/.claude/settings.json" ] || fail "$shell: the settings.json symlink was replaced"
  cmp -s "$settings" "$work/$shell/before.json" || fail "$shell: settings.json was changed"
  [ -n "$(find "$settings" -perm 600)" ] || fail "$shell: the mode of settings.json was changed"
  [ "$(ls "$home/.claude" | tr '\n' ' ')" = "awesome-statusline.sh settings.json " ] ||
    fail "$shell: unexpected files in the config directory"
  renders "$home" "$command" || fail "$shell: '$command' does not render"

  # CLAUDE_CONFIG_DIR, with the path replaced as Step 2 says.
  config="$work/$shell/my config"
  command="$(run "$shell" "$home/unused" "$config" | status_command)" || fail "$shell: CLAUDE_CONFIG_DIR"
  case "$command" in *"$default_path"*) ;; *) fail "the installer no longer writes $default_path: $command" ;; esac
  command="${command%%"$default_path"*}'$config/awesome-statusline.sh'${command#*"$default_path"}"
  renders "$home/unused" "$command" || fail "$shell: '$command' does not render"
  [ ! -e "$home/unused" ] || fail "$shell: wrote to HOME although CLAUDE_CONFIG_DIR is set"

  # A failed download must not look like a successful install.
  mkdir -p "$work/bin"
  printf '#!/bin/sh\nexit 22\n' >"$work/bin/curl"
  chmod +x "$work/bin/curl"
  if PATH="$work/bin:$PATH" run "$shell" "$home" "$work/$shell/failed"; then fail "$shell: a failed download exits 0"; fi
  [ ! -e "$work/$shell/failed" ] || fail "$shell: a failed download left files behind"

  echo "ok: $shell"
done
