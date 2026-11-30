# Troubleshooting — failures that cost real time

## "token 无效或已过期" on every API call
The JWT expired (they are short by default). `./scripts/token.sh` re-mints from `jwt.key`.
If `jwt.key` is missing, the UI password is the only other way in and you may not have it.

## Task creation returns `duplicate key value violates unique constraint "explorations_pkey"`
The Postgres sequences are behind the restored rows. `up.sh` repairs them at boot; if you created
tasks outside the script, run:

```bash
db.sh "select setval('explorations_id_seq',(select max(id) from explorations))"
db.sh "select setval('tasks_id_seq',(select max(id) from tasks))"
```

## Task is running but ignores the description you set
`PATCH /api/tasks/{id}` does not reliably write `description`/`goal`. Create the task with `POST` and
the full body (`task-create.sh` does this). If you already created it wrong, fix the row directly and
pause/resume so the planner re-reads:

```bash
db.sh "update tasks set description='...', goal='...' where id=8"
task-control.sh 8 pause && sleep 2 && task-control.sh 8 resume
```

Even then, a running intent seeded from the bad goal keeps running — cancel the task and create a
fresh one rather than fighting it.

## Agent wanders off-target / creates no assets
No scope rows. `[seed] task N: could not resolve target host` in `artex-run.log` is the tell. Add
scope (`scripts/task-create.sh` does it; or POST `/api/tasks/{id}/scope` with `{"kind":"subdomain",
"value":"api.example.com"}`). The field is `value`; anything else returns `value cannot be empty`.

## Scope POST returns 400 `value 不能为空`
You sent `domain` instead of `value`.

## Browser tools fail / Cloudflare "Just a moment"
`browser-up.sh` clears the `SingletonLock` and launches with CDP on 61992. Then:
- If the page is a Turnstile challenge, a human must click the checkbox; ARTEX cannot.
- A new Playwright *context* loses the Cloudflare cookie — always reuse the existing page.
- Machine restart kills Chrome; re-run `browser-up.sh` and log in again if the profile lost its session.

## Parallel workers fight over the same account
Two intents using one account will close each other's positions and produce contradictory PnL. Assign
accounts per worker in the brief, or serialise by pausing one intent.

## Cost spike
`llm_usage` is the meter. A task stuffing 50k tokens per call at 3-way concurrency burns fast on
uncached providers. Mitigations: lower `max_tokens` (`profile.sh set 2 <model> high 8192`), reduce
worker count, and pause rather than kill when a thread is going in circles.

## Provider 402 / 429
`GET https://api.deepseek.com/user/balance` (or the equivalent) tells you if it is balance or rate.
The key lives in `llm_profiles.api_key`; test it directly before blaming ARTEX.

## The server will not start
`artex-run.log` in `$ARTEX_HOME`. Common causes: postgres not up (container exited), the port is taken
by an old process (`pkill -f 'artex -addr'`), or `config.json` pointing at a dead DB.
