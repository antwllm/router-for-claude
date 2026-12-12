#!/bin/bash
# Removes Router for Claude and gives claude:// links back to Claude Desktop.
# Claude instances, their data, and the terminal commands and launcher apps made for them stay.
#   --purge   also delete Router for Claude's settings and log
set -uo pipefail

for dir in /Applications "$HOME/Applications"; do
  APP="$dir/Router for Claude.app"
  [ -d "$APP" ] || continue
  "$APP/Contents/MacOS/RouterForClaude" release >/dev/null 2>&1
  "$APP/Contents/MacOS/RouterForClaude" login off >/dev/null 2>&1
  pkill -x RouterForClaude 2>/dev/null
  /System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister -u "$APP" 2>/dev/null
  rm -rf "$APP"
  echo "Removed $APP"
done
rm -f "$HOME/.local/bin/router-for-claude"

if [ "${1:-}" = "--purge" ]; then
  rm -rf "$HOME/Library/Application Support/Router for Claude/settings.json" "$HOME/Library/Logs/RouterForClaude.log"
  echo "Settings and log deleted (instance folders kept)."
fi
echo "claude:// links are back with Claude Desktop."
