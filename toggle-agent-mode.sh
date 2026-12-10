#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Agent Mode
# @raycast.mode compact
# @raycast.packageName System
# @raycast.icon 🤖
# @raycast.description Keep agents running, mute audio, and turn off the displays.

set -euo pipefail

state_dir="$HOME/Library/Caches/com.asantos00.agent-mode"
pid_file="$state_dir/caffeinate.pid"
lock_dir="$state_dir/toggle.lock"
mkdir -p "$state_dir"

if ! mkdir "$lock_dir" 2>/dev/null; then
  printf 'Agent Mode is already being toggled.\n'
  exit 0
fi
trap 'rmdir "$lock_dir" 2>/dev/null || true' EXIT

agent_mode_pid() {
  [[ -f "$pid_file" ]] || return 1

  local pid command
  pid="$(cat "$pid_file" 2>/dev/null || true)"
  [[ "$pid" =~ ^[0-9]+$ ]] || return 1
  kill -0 "$pid" 2>/dev/null || return 1

  command="$(ps -p "$pid" -o command= 2>/dev/null || true)"
  [[ "$command" == "/usr/bin/caffeinate -i" ]] || return 1

  printf '%s' "$pid"
}

if ! agent_mode_pid >/dev/null; then
  rm -f "$pid_file"
  nohup /usr/bin/caffeinate -i </dev/null >"$state_dir/caffeinate.log" 2>&1 &
  pid=$!
  printf '%s\n' "$pid" >"$pid_file"

  sleep 0.1
  if ! agent_mode_pid >/dev/null; then
    rm -f "$pid_file"
    printf 'Could not start Agent Mode.\n' >&2
    exit 1
  fi
fi

if [[ "${AGENT_MODE_SKIP_AUDIO_MUTE:-0}" != "1" ]]; then
  /usr/bin/osascript -e 'set volume with output muted'
fi

printf 'Agent Mode active — agents keep running, audio is muted, and displays are going to sleep.\n'

if [[ "${AGENT_MODE_SKIP_DISPLAY_SLEEP:-0}" != "1" ]]; then
  /usr/bin/pmset displaysleepnow
fi
