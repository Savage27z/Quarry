#!/usr/bin/env bash
# Dump findings (reportable) and recent facts for a task.
# usage: findings.sh <task_id> [fact_limit]
set -euo pipefail
. "$(dirname "$0")/env.sh"
ID="${1:?usage: findings.sh ID [fact_limit]}"
LIMIT="${2:-12}"
echo "== findings (task $ID)"
psql -tAc "select id||' | '||severity||' | '||status||' | '||left(name,90) from findings where task_id=$ID order by id"
echo
echo "== facts (newest $LIMIT)"
psql -tAc "select id||' | '||coalesce(payload->>'summary','') from exploration_nodes
           where exploration_id=(select exploration_id from tasks where id=$ID) and kind='fact'
           order by id desc limit $LIMIT"
echo
echo "== state"
psql -tAc "select kind||' '||state||' = '||count(*) from exploration_nodes
           where exploration_id=(select exploration_id from tasks where id=$ID)
           group by kind, state order by kind, state"
