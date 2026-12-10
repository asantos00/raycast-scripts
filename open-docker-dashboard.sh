#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Open Docker Dashboard
# @raycast.mode compact
# @raycast.packageName Docker
# @raycast.icon 🐳
# @raycast.description Start Oriel on demand and open the local Docker dashboard.

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

port="${ORIEL_PORT:-4321}"
dashboard_url="http://127.0.0.1:$port"
oriel_bin="${ORIEL_BIN:-oriel}"
state_dir="$HOME/Library/Caches/com.asantos00.oriel-dashboard"
pid_file="$state_dir/oriel.pid"
mkdir -p "$state_dir"

if ! command -v "$oriel_bin" >/dev/null 2>&1; then
  printf 'Oriel is not installed. Run: brew install ParadoxInfinite/oriel/oriel\n' >&2
  exit 1
fi

if ! /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
  rm -f "$pid_file"
  nohup "$oriel_bin" -no-open -port "$port" </dev/null >"$state_dir/oriel.log" 2>&1 &
  printf '%s\n' "$!" >"$pid_file"

  for _ in {1..20}; do
    if /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
      break
    fi
    sleep 0.25
  done
fi

if ! /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
  rm -f "$pid_file"
  printf 'Oriel did not become available at %s. Run: oriel doctor\n' "$dashboard_url" >&2
  exit 1
fi

/usr/bin/open "$dashboard_url"
printf 'Oriel started on demand at %s. Run “Stop Docker Dashboard” when finished.\n' "$dashboard_url"
