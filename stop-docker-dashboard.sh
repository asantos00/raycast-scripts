#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Stop Docker Dashboard
# @raycast.mode compact
# @raycast.packageName Docker
# @raycast.icon 🐳
# @raycast.description Stop the on-demand Oriel dashboard and release its resources.

set -euo pipefail

state_dir="$HOME/Library/Caches/com.asantos00.oriel-dashboard"
pid_file="$state_dir/oriel.pid"

if [[ ! -f "$pid_file" ]]; then
  printf 'The on-demand Oriel dashboard is not running.\n'
  exit 0
fi

pid="$(cat "$pid_file" 2>/dev/null || true)"
if [[ ! "$pid" =~ ^[0-9]+$ ]] || ! kill -0 "$pid" 2>/dev/null; then
  rm -f "$pid_file"
  printf 'The on-demand Oriel dashboard is not running.\n'
  exit 0
fi

command="$(ps -p "$pid" -o command= 2>/dev/null || true)"
if [[ "$command" != *"oriel -no-open -port "* ]]; then
  rm -f "$pid_file"
  printf 'Refusing to stop PID %s because it is not the managed Oriel dashboard.\n' "$pid" >&2
  exit 1
fi

kill "$pid"
for _ in {1..20}; do
  if ! kill -0 "$pid" 2>/dev/null; then
    rm -f "$pid_file"
    printf 'Docker Dashboard stopped. Oriel is no longer using resources.\n'
    exit 0
  fi
  sleep 0.1
done

printf 'Oriel did not stop cleanly; its PID remains in %s.\n' "$pid_file" >&2
exit 1
