#!/usr/bin/env bash
# Inject a priority fact into a running task so the planner re-prioritises.
# usage: steer.sh <task_id> <note.md> [priority]
# First line of the note becomes the summary, the rest becomes the detail.
set -euo pipefail
. "$(dirname "$0")/env.sh"
ID="${1:?usage: steer.sh ID note.md [priority]}"
NOTE="${2:?usage: steer.sh ID note.md [priority]}"
PRIO="${3:-10}"
[ -f "$NOTE" ] || die "no such file: $NOTE"

python3 - "$ID" "$NOTE" "$PRIO" <<'PY' > /tmp/artex-steer.sql
import json, sys
task_id, path, prio = sys.argv[1], sys.argv[2], int(sys.argv[3])
text = open(path).read().strip()
summary, _, detail = text.partition('\n')
summary = summary.lstrip('# ').strip()
payload = json.dumps({"summary": summary, "detail": detail.strip() or summary,
                      "confidence": "observed", "priority": prio})
q = "'" + payload.replace("'", "''") + "'"
print(f"""insert into exploration_nodes (exploration_id, kind, payload, priority, state, origin, created_at, updated_at)
select exploration_id, 'fact', {q}::jsonb, {prio}, 'confirmed', 'manual', now(), now() from tasks where id = {int(task_id)};""")
PY
psql -q -f /tmp/artex-steer.sql
echo "steered task $ID (priority $PRIO)"
