#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Open Docker Dashboard
# @raycast.mode compact
# @raycast.packageName Docker
# @raycast.icon 🐳
# @raycast.description Open the local Oriel dashboard for containers, images, volumes, logs, and Colima.

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

dashboard_url="${ORIEL_URL:-http://127.0.0.1:4321}"
oriel_bin="${ORIEL_BIN:-oriel}"

if ! command -v "$oriel_bin" >/dev/null 2>&1; then
  printf 'Oriel is not installed. Run: brew install ParadoxInfinite/oriel/oriel\n' >&2
  exit 1
fi

if ! /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
  "$oriel_bin" service install >/dev/null

  for _ in {1..20}; do
    if /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
      break
    fi
    sleep 0.25
  done
fi

if ! /usr/bin/curl -fsS "$dashboard_url" >/dev/null 2>&1; then
  printf 'Oriel did not become available at %s. Run: oriel doctor\n' "$dashboard_url" >&2
  exit 1
fi

/usr/bin/open "$dashboard_url"
printf 'Opening Docker Dashboard…\n'
