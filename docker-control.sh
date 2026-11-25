#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Docker Control
# @raycast.mode compact
# @raycast.packageName Docker
# @raycast.icon 🐳
# @raycast.description Open lazydocker or control the local Colima Docker VM.
# @raycast.argument1 { "type": "dropdown", "placeholder": "Action", "data": [{ "title": "Open lazydocker", "value": "open" }, { "title": "Show status", "value": "status" }, { "title": "Start Docker", "value": "start" }, { "title": "Restart Docker", "value": "restart" }, { "title": "Stop Docker gracefully", "value": "stop" }, { "title": "Force stop Docker", "value": "force-stop" }] }

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

profile="${COLIMA_PROFILE:-dev}"
colima_bin="${COLIMA_BIN:-colima}"
script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
action="${1:-status}"

colima_running() {
  "$colima_bin" status --profile "$profile" >/dev/null 2>&1
}

case "$action" in
  open)
    "$script_dir/open-lazydocker.sh"
    printf 'Opening lazydocker…\n'
    ;;
  status)
    if colima_running; then
      "$colima_bin" status --profile "$profile"
    else
      printf 'Docker is stopped (Colima profile: %s).\n' "$profile"
    fi
    ;;
  start)
    if colima_running; then
      printf 'Docker is already running (Colima profile: %s).\n' "$profile"
    else
      "$colima_bin" start --profile "$profile"
      printf 'Docker started.\n'
    fi
    ;;
  restart)
    if colima_running; then
      "$colima_bin" stop --profile "$profile"
    fi
    "$colima_bin" start --profile "$profile"
    printf 'Docker restarted.\n'
    ;;
  stop)
    if colima_running; then
      "$colima_bin" stop --profile "$profile"
      printf 'Docker stopped gracefully.\n'
    else
      printf 'Docker is already stopped (Colima profile: %s).\n' "$profile"
    fi
    ;;
  force-stop)
    if colima_running; then
      "$colima_bin" stop --force --profile "$profile"
      printf 'Docker force-stopped.\n'
    else
      printf 'Docker is already stopped (Colima profile: %s).\n' "$profile"
    fi
    ;;
  *)
    printf 'Unknown Docker action: %s\n' "$action" >&2
    exit 2
    ;;
esac
