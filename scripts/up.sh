#!/usr/bin/env bash
# Boot ARTEX: postgres -> sequence repair -> server -> health.
set -euo pipefail
. "$(dirname "$0")/env.sh"

[ -x "$ARTEX_HOME/artex" ] || die "binary not found at $ARTEX_HOME/artex"

echo "== postgres ($PG_CONTAINER)"
docker start "$PG_CONTAINER" >/dev/null 2>&1 || true
for i in $(seq 1 30); do
  psql -tAc 'select 1' >/dev/null 2>&1 && break
  sleep 1
done
psql -tAc 'select 1' >/dev/null 2>&1 || die "postgres did not come up on $PGHOST:$PGPORT"

# Sequences drift behind restored rows and break task creation (duplicate key on explorations_pkey).
psql -q -c "select setval('explorations_id_seq', coalesce((select max(id) from explorations),1))" >/dev/null
psql -q -c "select setval('tasks_id_seq',        coalesce((select max(id) from tasks),1))" >/dev/null

if arteX_ok; then
  echo "== server already up at $ARTEX_ADDR"
  exit 0
fi

echo "== server"
cd "$ARTEX_HOME"
pkill -f 'artex -addr' 2>/dev/null || true
sleep 1
nohup ./artex -addr ":8899" -proxy "" >> "$ARTEX_HOME/artex-run.log" 2>&1 &
for i in $(seq 1 30); do
  arteX_ok && break
  sleep 1
done
arteX_ok || die "server did not answer on $ARTEX_ADDR (see $ARTEX_HOME/artex-run.log)"

echo "== healthy: $(curl -s "$ARTEX_ADDR/api/health")"
echo "   next: ./scripts/token.sh"
