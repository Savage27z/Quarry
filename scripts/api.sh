#!/usr/bin/env bash
# Authenticated call: api.sh GET /api/tasks   |   api.sh POST /api/tasks '{"name":"x"}'
set -euo pipefail
. "$(dirname "$0")/env.sh"
METHOD="${1:?usage: api.sh METHOD PATH [JSON]}"
PATH_="${2:?usage: api.sh METHOD PATH [JSON]}"
BODY="${3:-}"
TOK="$(tok)"
[ -n "$TOK" ] || die "no token; run ./scripts/token.sh"
if [ -n "$BODY" ]; then
  curl -sS -m 60 -X "$METHOD" -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' -d "$BODY" "$ARTEX_ADDR$PATH_"
else
  curl -sS -m 60 -X "$METHOD" -H "Authorization: Bearer $TOK" "$ARTEX_ADDR$PATH_"
fi
