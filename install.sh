#!/bin/bash
# Turn the card on, now and at every login:
#   ./install.sh <Discord application ID> [--name <your name>] [--logo <https link>]
# Turn it off, and keep it off:
#   ./install.sh off
set -euo pipefail
label=ge.kito.claude-presence
service="gui/$UID/$label"
folder="$HOME/Library/Application Support/Claude Presence"
plist="$HOME/Library/LaunchAgents/$label.plist"
log="$HOME/Library/Logs/claude-presence.log"

fail() { echo "$1" >&2; exit 1; }
stop() {
  launchctl bootout "$service" 2>/dev/null || true
  for _ in {1..50}; do launchctl print "$service" >/dev/null 2>&1 || return 0; sleep 0.1; done
  fail "The old version did not stop."
}
xml() { printf '%s' "$1" | sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g'; }

if [[ "${1:-}" == off ]]; then
  stop
  launchctl disable "$service"
  echo "The card is off."
  exit
fi

usage="Usage: ./install.sh <Discord application ID> [--name <your name>] [--logo <https link>], or ./install.sh off"
[[ "${1:-}" =~ ^[0-9]{17,20}$ ]] || fail "$usage"
arguments=("$1"); shift
while (( $# )); do
  case "$1" in
    --name|--logo) [[ -n "${2:-}" ]] || fail "$usage"; arguments+=("$1=$2"); shift 2 ;;
    *) fail "$usage" ;;
  esac
done
node=$(command -v node) || fail "Claude Presence needs Node.js 20 or later: https://nodejs.org"
(( $("$node" -p 'process.versions.node.split(".")[0]') >= 20 )) || fail "Claude Presence needs Node.js 20 or later."

# macOS can stop background programs from reading folders like the Desktop, so the running copy lives in Library.
mkdir -p "$folder" "$HOME/Library/LaunchAgents" "$HOME/Library/Logs"
cd "$(dirname "$0")"
cp src/*.mjs "$folder/"
{
  cat <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>Label</key><string>$label</string>
  <key>RunAtLoad</key><true/>
  <key>KeepAlive</key><true/>
  <key>ProcessType</key><string>Background</string>
  <key>StandardOutPath</key><string>$(xml "$log")</string>
  <key>StandardErrorPath</key><string>$(xml "$log")</string>
  <key>ProgramArguments</key><array>
PLIST
  for argument in "$node" "$folder/main.mjs" "${arguments[@]}"; do echo "    <string>$(xml "$argument")</string>"; done
  echo "  </array></dict></plist>"
} > "$plist"
plutil -lint -s "$plist"
stop
already=$(cat "$log" 2>/dev/null | wc -c)
launchctl enable "$service"
launchctl bootstrap "gui/$UID" "$plist"

# The helper writes what happened in its log, so say that instead of hoping.
echo "Checking with Discord..."
for _ in {1..24}; do
  news=$(tail -c "+$((already + 1))" "$log" 2>/dev/null | tail -n 1)
  case "$news" in
    "") sleep 0.5 ;;
    *"Showing: "*) echo "The card is on. Look at your Discord profile."; exit ;;
    *"Discord is not open"*) echo "Almost there. Open the Discord app on this Mac, and the card shows up by itself."; exit ;;
    *"Invalid Client ID"*)
      stop
      launchctl disable "$service"
      fail "Discord doesn't know that number. Copy the Application ID again, then run this once more." ;;
    *) fail "Something went wrong: $news" ;;
  esac
done
echo "Almost there. Open Claude Code, and the card shows up by itself."
