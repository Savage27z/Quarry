#!/usr/bin/env bash
# Mint a bearer token signed with jwt.key (HS256, sub=ARTEX, 1 year).
set -euo pipefail
. "$(dirname "$0")/env.sh"
[ -f "$ARTEX_HOME/jwt.key" ] || die "missing $ARTEX_HOME/jwt.key"
python3 - "$ARTEX_HOME" <<'PY'
import base64, hmac, hashlib, json, sys, time
home = sys.argv[1]
key = open(home + '/jwt.key', 'rb').read()
b64 = lambda b: base64.urlsafe_b64encode(b).rstrip(b'=')
now = int(time.time())
h = b64(json.dumps({'alg': 'HS256', 'typ': 'JWT'}, separators=(',', ':')).encode())
p = b64(json.dumps({'sub': 'ARTEX', 'iat': now, 'exp': now + 86400 * 365}, separators=(',', ':')).encode())
sig = b64(hmac.new(key, h + b'.' + p, hashlib.sha256).digest())
tok = (h + b'.' + p + b'.' + sig).decode()
open(home + '/token.txt', 'w').write(tok)
print(tok)
PY
