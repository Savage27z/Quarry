#!/usr/bin/env bash
# Stop the ARTEX server; --all also stops postgres.
set -uo pipefail
. "$(dirname "$0")/env.sh"
pkill -f 'artex -addr' 2>/dev/null && echo "server stopped" || echo "server not running"
if [ "${1:-}" = "--all" ]; then
  docker stop "$PG_CONTAINER" >/dev/null 2>&1 && echo "postgres stopped"
fi
