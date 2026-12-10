#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Open lazydocker
# @raycast.mode silent
# @raycast.packageName asantos00
# @raycast.icon 🐳
# @raycast.description Start the active Colima profile if needed and open lazydocker in iTerm.

set -euo pipefail

export PATH="/opt/homebrew/bin:/usr/local/bin:$PATH"

current_context="$(docker context show 2>/dev/null || true)"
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
context="colima"
if [[ "$profile" != "default" ]]; then
  context="colima-$profile"
fi

printf -v quoted_profile '%q' "$profile"
printf -v quoted_context '%q' "$context"
command="export PATH=/opt/homebrew/bin:/usr/local/bin:\$PATH; if ! colima status --profile $quoted_profile >/dev/null 2>&1; then colima start --profile $quoted_profile || { printf 'Colima failed to start. Press Enter to close.\\n'; read -r; exit 1; }; fi; docker context use $quoted_context >/dev/null; exec lazydocker"

/usr/bin/osascript - "$command" <<'APPLESCRIPT'
on run argv
  set shellCommand to item 1 of argv
  tell application id "com.googlecode.iterm2"
    activate
    set lazydockerWindow to (create window with default profile)
    tell current session of lazydockerWindow
      write text shellCommand
    end tell
  end tell
end run
APPLESCRIPT
