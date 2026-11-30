#!/usr/bin/env bash
# Launch Chrome with a CDP port so ARTEX (or you) can drive a logged-in browser.
# usage: browser-up.sh [port]   -- profile persists at ~/.capy/browser/profile
set -euo pipefail
. "$(dirname "$0")/env.sh"
PORT="${1:-$CDP_PORT}"
PROFILE="$HOME/.capy/browser/profile"
rm -f "$PROFILE"/Singleton* 2>/dev/null || true
if curl -sf -m 2 "http://127.0.0.1:$PORT/json/version" >/dev/null 2>&1; then
  echo "chrome already listening on $PORT"; exit 0
fi
pgrep -f "remote-debugging-port=$PORT" >/dev/null 2>&1 && pkill -f "remote-debugging-port=$PORT"
nohup env DISPLAY="$DISPLAY" google-chrome-stable \
  --user-data-dir="$PROFILE" \
  --remote-debugging-address=127.0.0.1 --remote-debugging-port="$PORT" \
  --no-first-run --no-default-browser-check --window-position=0,0 --window-size=1600,900 \
  about:blank > /tmp/chrome-$PORT.log 2>&1 &
for i in $(seq 1 20); do
  curl -sf -m 2 "http://127.0.0.1:$PORT/json/version" >/dev/null 2>&1 && { echo "chrome up on $PORT"; exit 0; }
  sleep 1
done
die "chrome did not open the debugging port (see /tmp/chrome-$PORT.log)"
