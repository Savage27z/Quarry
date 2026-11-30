# Quarry — operating kit for the ARTEX engine

Quarry is the operating kit for **ARTEX**, an autonomous security-exploration engine: a single Go
binary that plans a goal tree, spawns worker intents, calls an LLM in a loop, runs shell and browser
tools, and records *findings* in Postgres. Everything needed to run and drive it from a cold machine
is here, written for a Capy agent (or a human) picking it up with no prior context.

The engine is a self-contained 43 MB Go binary, committed at `engine/artex`. It creates its own
Postgres schema on first run, so a fresh machine needs nothing but Docker and this repo.

---

## Install

One command on a fresh machine — postgres container, engine binary, schema, LLM profile, token:

```bash
./install.sh
```

Environment overrides: `ARTEX_HOME` (default `/workspace/artex-run`), `PGPORT` (55432),
`PG_CONTAINER` (`artex-pg`), `ARTEX_PORT` (8899), and for the LLM profile `ARTEX_LLM_BASE_URL`,
`ARTEX_LLM_MODEL`, `ARTEX_LLM_KEY`, `ARTEX_LLM_EFFORT`. Without a key it installs and runs, and the
engine stays idle until you set the profile.

## Quickstart (already installed)

```bash
cd /workspace/quarry
./scripts/up.sh                       # postgres + server, fixes sequence drift, waits for health
./scripts/token.sh                    # mint a bearer token (expires yearly, re-mint any time)
./scripts/api.sh GET /api/tasks       # talk to the API

./scripts/task-create.sh \
  "example: if.market leaderboard" \
  briefs/TEMPLATE.md \
  "Prove or disprove X with a reproducible request sequence." \
  api.example.com www.example.com     # scope domains, optional but recommended
```

`task-create.sh` prints the task id. Then:

```bash
./scripts/findings.sh 9        # facts + findings as they land
./scripts/monitor.sh 9 900     # 15-minute live window (usage, findings, intents)
./scripts/task-control.sh 9 pause|resume|cancel
./scripts/steer.sh 9 note.md 10   # inject a priority fact to redirect a running task
```

---

## What the pieces are

| Piece | Where | Notes |
|---|---|---|
| Binary | `engine/artex` → installed to `$ARTEX_HOME/artex` | Go, self-contained, `-addr :8899` |
| Postgres | docker container `artex-pg`, port 55432 | db `artex_kit2`, user/pass `artex`/`artex` |
| Config | `/workspace/artex-run/config.json` | DB connection only |
| JWT key | `/workspace/artex-run/jwt.key` | 32 bytes; HS256 `sub: ARTEX` |
| Data | `/workspace/artex-run/data/` | task workspaces, transcripts, screenshots |
| Skills | `/workspace/artex-run/skills/` | repo-local skills the agent can load |
| LLM profile | Postgres `llm_profiles` | one row: provider, model, effort, max_tokens |

## Mental model

A **task** is a goal plus a scope (domains). The task owns an **exploration**: a graph of nodes.

- `goal` — what to prove or disprove.
- `intent` — a concrete experiment a worker is executing right now (up to N in parallel).
- `fact` — a durable, confidence-tagged finding (`observed`, `inferred`, `hypothesis`).
- `finding` — a fact promoted to reportable output (severity, name, evidence).

Workers run the LLM in a tool loop with Bash, Write, HTTP and browser tools, and write their scripts
to `data/tasks/<id>/i<node>/`. Steering a running task = inserting a high-priority `fact` node; the
planner reads the graph every round and re-prioritises.

## Cost

The bill is the LLM provider's, per token. With DeepSeek's cache, a dense hour of exploration has cost
under $0.30 here; a runaway task can burn much more. Watch `llm_usage` (the monitor does) and pause
rather than kill when a task is going in circles.

---

## Files here

```
scripts/up.sh            boot postgres + server, repair sequences, health check
scripts/down.sh          stop server (and optionally postgres)
scripts/token.sh         mint/refresh the bearer token
scripts/api.sh           curl wrapper with auth: api.sh GET /api/tasks
scripts/db.sh            psql wrapper: db.sh "select ..."
scripts/task-create.sh   create task + add scope domains
scripts/task-control.sh  pause / resume / cancel
scripts/steer.sh         inject a fact node to redirect a running task
scripts/findings.sh      dump facts and findings
scripts/monitor.sh       timed live window
scripts/profile.sh       show or set the LLM profile (model, effort, max_tokens)
scripts/browser-up.sh    launch Chrome with a CDP port + clear the profile lock
briefs/TEMPLATE.md       starting point for a task brief
docs/ARCHITECTURE.md     how it fits together
docs/API.md              every endpoint that matters, with payload shapes
docs/PLAYBOOK-WEB.md     running a web-app engagement end to end
docs/TROUBLESHOOTING.md  the failure modes that cost real time
```
