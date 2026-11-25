#!/bin/bash

# @raycast.author asantos00
# @authorURL https://github.com/asantos00
# @raycast.schemaVersion 1
# @raycast.title Open lazydocker
# @raycast.mode silent
# @raycast.packageName asantos00
# @raycast.icon 🐳
# @raycast.description Start the dev Colima profile if needed and open lazydocker in iTerm.

set -euo pipefail

command='export PATH=/opt/homebrew/bin:/usr/local/bin:$PATH; if ! colima status --profile dev >/dev/null 2>&1; then colima start --profile dev || { printf "Colima failed to start. Press Enter to close.\\n"; read -r; exit 1; }; fi; exec lazydocker'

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
