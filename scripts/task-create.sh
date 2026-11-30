#!/usr/bin/env bash
# Create a task from a brief file, register scope domains, print the task id.
# usage: task-create.sh "task name" brief.md "goal text" [domain ...]
# env: ARTEX_PROFILE (llm_profile_id, default 2)
set -euo pipefail
. "$(dirname "$0")/env.sh"
NAME="${1:?usage: task-create.sh NAME BRIEF.md GOAL [domain ...]}"
BRIEF="${2:?missing brief file}"
GOAL="${3:?missing goal}"
shift 3
DOMAINS=("$@")
PROFILE_ID="${ARTEX_PROFILE:-2}"
[ -f "$BRIEF" ] || die "no such brief: $BRIEF"
TOK="$(tok)"; [ -n "$TOK" ] || die "no token; run ./scripts/token.sh"

REQ=$(python3 - "$NAME" "$BRIEF" "$GOAL" "$PROFILE_ID" <<'PY'
import json, sys
name, brief_path, goal, profile = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
print(json.dumps({"name": name, "description": open(brief_path).read(),
                  "goal": goal, "llm_profile_id": profile}))
PY
)

RESP=$(curl -sS -m 60 -X POST -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' -d "$REQ" "$ARTEX_ADDR/api/tasks")
TASK_ID=$(printf '%s' "$RESP" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d.get("id",""))' 2>/dev/null || true)
[ -n "$TASK_ID" ] || die "task creation failed: $RESP"

for d in "${DOMAINS[@]:-}"; do
  [ -n "$d" ] || continue
  curl -sS -m 30 -X POST -H "Authorization: Bearer $TOK" -H 'Content-Type: application/json' \
    -d "$(python3 -c 'import json,sys; print(json.dumps({"kind":"subdomain","value":sys.argv[1],"source":"agent","reason":"Target named in the task brief."}))' "$d")" \
    "$ARTEX_ADDR/api/tasks/$TASK_ID/scope" >/dev/null
done

echo "$TASK_ID"
echo "task $TASK_ID created; follow with: ./scripts/monitor.sh $TASK_ID 900" >&2
