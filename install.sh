#!/usr/bin/env bash
# Install Quarry on a fresh machine: postgres, engine binary, config, LLM profile, token.
#
#   ./install.sh                       # defaults: ARTEX_HOME=/workspace/artex-run, pg on 55432
#   ARTEX_HOME=~/artex ./install.sh    # elsewhere
#
# LLM provider (optional, prompted otherwise):
#   ARTEX_LLM_BASE_URL  e.g. https://api.deepseek.com/v1
#   ARTEX_LLM_MODEL     e.g. deepseek-flash
#   ARTEX_LLM_KEY       provider API key
#   ARTEX_LLM_EFFORT    low|high|max (default high)
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
export ARTEX_HOME="${ARTEX_HOME:-/workspace/artex-run}"
PG_CONTAINER="${PG_CONTAINER:-artex-pg}"
PGPORT="${PGPORT:-55432}"
PGUSER="${PGUSER:-artex}"
PGPASSWORD="${PGPASSWORD:-artex}"
PGDATABASE="${ARTEX_PGDATABASE:-artex_kit2}"
ARTEX_PORT="${ARTEX_PORT:-8899}"
export ARTEX_ADDR="${ARTEX_ADDR:-http://127.0.0.1:$ARTEX_PORT}"

say() { printf '\033[1m== %s\033[0m\n' "$*"; }
die() { echo "error: $*" >&2; exit 1; }

say "checking prerequisites"
command -v docker >/dev/null || die "docker is required"
command -v python3 >/dev/null || die "python3 is required (token minting)"
command -v curl >/dev/null || die "curl is required"
[ -x "$ROOT/engine/artex" ] || die "engine binary missing: $ROOT/engine/artex"

say "directory $ARTEX_HOME"
mkdir -p "$ARTEX_HOME"
cp -f "$ROOT/engine/artex" "$ARTEX_HOME/artex"
chmod +x "$ARTEX_HOME/artex"
[ -f "$ARTEX_HOME/jwt.key" ] || head -c 32 /dev/urandom > "$ARTEX_HOME/jwt.key"
chmod 600 "$ARTEX_HOME/jwt.key"

cat > "$ARTEX_HOME/config.json" <<JSON
{"database":{"host":"127.0.0.1","port":$PGPORT,"user":"$PGUSER","password":"$PGPASSWORD","dbname":"$PGDATABASE","sslmode":"disable"}}
JSON

say "postgres ($PG_CONTAINER on :$PGPORT)"
if docker inspect "$PG_CONTAINER" >/dev/null 2>&1; then
  docker start "$PG_CONTAINER" >/dev/null
else
  docker run -d --name "$PG_CONTAINER" \
    -e POSTGRES_USER="$PGUSER" -e POSTGRES_PASSWORD="$PGPASSWORD" -e POSTGRES_DB="$PGDATABASE" \
    -p "$PGPORT:5432" postgres:17-alpine >/dev/null
fi
export PGPASSWORD PGHOST=127.0.0.1 PGPORT PGUSER PGDATABASE
for i in $(seq 1 60); do psql -tAc 'select 1' >/dev/null 2>&1 && break; sleep 1; done
psql -tAc 'select 1' >/dev/null 2>&1 || die "postgres did not accept connections"

say "engine (creates its schema on first run)"
cd "$ARTEX_HOME"
if curl -sf -m 2 "$ARTEX_ADDR/api/health" >/dev/null 2>&1; then
  echo "   an engine is already answering on $ARTEX_ADDR — reusing it"
else
  nohup ./artex -addr ":$ARTEX_PORT" -proxy "" >> "$ARTEX_HOME/artex-run.log" 2>&1 &
  for i in $(seq 1 60); do
    curl -sf -m 2 "$ARTEX_ADDR/api/health" >/dev/null 2>&1 && break
    sleep 1
  done
  curl -sf -m 2 "$ARTEX_ADDR/api/health" >/dev/null 2>&1 || die "engine did not answer (see $ARTEX_HOME/artex-run.log)"
fi

say "LLM profile"
if [ -n "${ARTEX_LLM_KEY:-}" ]; then
  BASE_URL="${ARTEX_LLM_BASE_URL:-https://api.deepseek.com/v1}"
  MODEL="${ARTEX_LLM_MODEL:-deepseek-flash}"
  EFFORT="${ARTEX_LLM_EFFORT:-high}"
  psql -q -v ON_ERROR_STOP=1 <<SQL
insert into llm_profiles (name, format, model, context_window_k, reasoning_effort, streaming, max_tokens, is_default, priority, base_url, api_key)
select 'Quarry default','openai','$MODEL',1048,'$EFFORT',true,8192,true,0,'$BASE_URL','$ARTEX_LLM_KEY'
where not exists (select 1 from llm_profiles);
SQL
  psql -q -c "update llm_profiles set base_url='$BASE_URL', api_key='$ARTEX_LLM_KEY', model='$MODEL', reasoning_effort='$EFFORT'" \
    -c "update llm_profiles set is_default=false where id not in (select min(id) from llm_profiles)" -c "update llm_profiles set is_default=true where id=(select min(id) from llm_profiles)"
  echo "   profile configured: $MODEL via $BASE_URL ($EFFORT)"
else
  echo "   skipped — no ARTEX_LLM_KEY set. Configure later with:"
  echo "     psql -c \"update llm_profiles set base_url='...', api_key='...', model='...'\""
fi

say "token"
"$ROOT/scripts/token.sh" >/dev/null && echo "   written to $ARTEX_HOME/token.txt"

say "done"
echo "   health : $(curl -s "$ARTEX_ADDR/api/health")"
echo "   tasks  : $(ARTEX_HOME=$ARTEX_HOME "$ROOT/scripts/api.sh" GET /api/tasks | head -c 80)..."
echo
echo "   next   : $ROOT/scripts/task-create.sh \"name\" briefs/TEMPLATE.md \"goal\" api.example.com"
