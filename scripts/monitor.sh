#!/usr/bin/env bash
# Live window: usage, findings, intent states every 90s.
# usage: monitor.sh <task_id> [seconds] [logfile]
set -euo pipefail
. "$(dirname "$0")/env.sh"
ID="${1:?usage: monitor.sh ID [seconds] [logfile]}"
SECS="${2:-900}"
LOG="${3:-$ARTEX_HOME/task${ID}-monitor.log}"
END=$(( $(date +%s) + SECS ))
: > "$LOG"
while [ "$(date +%s)" -lt "$END" ]; do
  {
    echo "=== $(date -u +%H:%M:%SZ)"
    psql -tAc "select count(*)||' calls, '||coalesce(sum(input_tokens),0)/1000||'k in, '||coalesce(sum(output_tokens),0)/1000||'k out' from llm_usage where task_id='$ID'"
    psql -tAc "select coalesce(severity,'')||' | '||left(coalesce(name,''),140) from findings where task_id='$ID' order by id"
    psql -tAc "select 'intents '||state||'='||count(*) from exploration_nodes where exploration_id=(select exploration_id from tasks where id='$ID') and kind='intent' group by state"
    psql -tAc "select left(coalesce(summary,detail,''),160) from activity where exploration_id=(select exploration_id from tasks where id='$ID') order by id desc limit 2"
  } >> "$LOG" 2>&1
  sleep 90
done
tail -40 "$LOG"
