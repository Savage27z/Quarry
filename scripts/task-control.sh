#!/usr/bin/env bash
# usage: task-control.sh <task_id> pause|resume|cancel
set -euo pipefail
. "$(dirname "$0")/env.sh"
ID="${1:?usage: task-control.sh ID pause|resume|cancel}"
ACTION="${2:?usage: task-control.sh ID pause|resume|cancel}"
TOK="$(tok)"; [ -n "$TOK" ] || die "no token"
curl -sS -m 30 -X POST -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' \
  -d "{\"action\":\"$ACTION\"}" "$ARTEX_ADDR/api/tasks/$ID/control"; echo
