#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Stop Agent Mode
# @raycast.mode compact
# @raycast.packageName System
# @raycast.icon 🛌
# @raycast.description Restore normal automatic sleep and unmute audio.

set -euo pipefail

state_dir="$HOME/Library/Caches/com.asantos00.agent-mode"
pid_file="$state_dir/caffeinate.pid"

if [[ -f "$pid_file" ]]; then
  pid="$(cat "$pid_file" 2>/dev/null || true)"
  if [[ "$pid" =~ ^[0-9]+$ ]] && kill -0 "$pid" 2>/dev/null; then
    command="$(ps -p "$pid" -o command= 2>/dev/null || true)"
    if [[ "$command" == "/usr/bin/caffeinate -i" ]]; then
      kill "$pid"
    fi
  fi
  rm -f "$pid_file"
fi

if [[ "${AGENT_MODE_SKIP_AUDIO_UNMUTE:-0}" != "1" ]]; then
  /usr/bin/osascript -e 'set volume without output muted'
fi

printf 'Agent Mode stopped — automatic sleep is restored and audio is unmuted.\n'
