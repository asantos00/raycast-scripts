#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Docker Control
# @raycast.mode compact
# @raycast.packageName Docker
# @raycast.icon 🐳
# @raycast.description Open a Docker dashboard or control the local Colima VM.
# @raycast.argument1 { "type": "dropdown", "placeholder": "Action", "data": [{ "title": "Open web dashboard", "value": "dashboard" }, { "title": "Stop web dashboard", "value": "stop-dashboard" }, { "title": "Open terminal dashboard", "value": "terminal" }, { "title": "Show status", "value": "status" }, { "title": "Start Docker", "value": "start" }, { "title": "Restart Docker", "value": "restart" }, { "title": "Stop Docker gracefully", "value": "stop" }, { "title": "Force stop Docker", "value": "force-stop" }] }

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

colima_bin="${COLIMA_BIN:-colima}"
docker_bin="${DOCKER_BIN:-docker}"
script_dir="$(cd -- "$(dirname -- "$0")" && pwd)"
action="${1:-status}"

current_context="$($docker_bin context show 2>/dev/null || true)"
case "$current_context" in
  colima)
    detected_profile="default"
    ;;
  colima-*)
    detected_profile="${current_context#colima-}"
    ;;
  *)
    detected_profile="default"
    ;;
esac
profile="${COLIMA_PROFILE:-$detected_profile}"

colima_running() {
  "$colima_bin" status --profile "$profile" >/dev/null 2>&1
}

use_profile_context() {
  local context="colima"
  if [[ "$profile" != "default" ]]; then
    context="colima-$profile"
  fi
  "$docker_bin" context use "$context" >/dev/null
}

case "$action" in
  dashboard)
    "$script_dir/open-docker-dashboard.sh"
    ;;
  stop-dashboard)
    "$script_dir/stop-docker-dashboard.sh"
    ;;
  terminal)
    "$script_dir/open-lazydocker.sh"
    printf 'Opening lazydocker…\n'
    ;;
  status)
    if colima_running; then
      printf 'Colima profile: %s · Docker context: %s\n\n' "$profile" "$current_context"
      "$docker_bin" ps --format 'table {{.Names}}\t{{.Image}}\t{{.Status}}\t{{.Ports}}'
    else
      printf 'Docker is stopped (Colima profile: %s · context: %s).\n' "$profile" "$current_context"
    fi
    ;;
  start)
    if colima_running; then
      use_profile_context
      printf 'Docker is already running (Colima profile: %s).\n' "$profile"
    else
      "$colima_bin" start --profile "$profile"
      use_profile_context
      printf 'Docker started (Colima profile: %s).\n' "$profile"
    fi
    ;;
  restart)
    if colima_running; then
      "$colima_bin" stop --profile "$profile"
    fi
    "$colima_bin" start --profile "$profile"
    use_profile_context
    printf 'Docker restarted (Colima profile: %s).\n' "$profile"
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
