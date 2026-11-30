#!/usr/bin/env bash
# Shared environment for all ARTEX scripts.
export ARTEX_HOME="${ARTEX_HOME:-/workspace/artex-run}"
export ARTEX_ADDR="${ARTEX_ADDR:-http://127.0.0.1:8899}"
export PGPASSWORD="${PGPASSWORD:-artex}"
export PGHOST="${PGHOST:-127.0.0.1}"
export PGPORT="${PGPORT:-55432}"
export PGUSER="${PGUSER:-artex}"
export PGDATABASE="${PGDATABASE:-artex_kit2}"
export PG_CONTAINER="${PG_CONTAINER:-artex-pg}"
export CDP_PORT="${CDP_PORT:-61992}"
export DISPLAY="${DISPLAY:-:9}"

arteX_ok() { curl -sf -m 3 "$ARTEX_ADDR/api/health" >/dev/null 2>&1; }

tok() { cat "$ARTEX_HOME/token.txt" 2>/dev/null; }

die() { echo "error: $*" >&2; exit 1; }
