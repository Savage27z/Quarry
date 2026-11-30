#!/usr/bin/env bash
# psql passthrough: db.sh "select id,status from tasks order by id"
set -euo pipefail
. "$(dirname "$0")/env.sh"
psql -tAc "$1"
