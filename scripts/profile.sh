#!/usr/bin/env bash
# Show or change the LLM profile. usage: profile.sh [show] | profile.sh set <id> <model> <effort> <max_tokens>
set -euo pipefail
. "$(dirname "$0")/env.sh"
case "${1:-show}" in
  show)
    psql -c "select id,name,format,model,reasoning_effort,max_tokens,is_default from llm_profiles order by id" ;;
  set)
    ID="${2:?id}"; MODEL="${3:?model}"; EFFORT="${4:-high}"; MAXTOK="${5:-8192}"
    psql -q -c "update llm_profiles set model='$MODEL', reasoning_effort='$EFFORT', max_tokens=$MAXTOK where id=$ID"
    echo "profile $ID -> $MODEL ($EFFORT, max $MAXTOK)";;
  *) die "usage: profile.sh [show] | profile.sh set <id> <model> <effort> <max_tokens>" ;;
esac
