# Quarry — instructions for Capy agents

You are driving Quarry, the operating kit for the ARTEX exploration engine. This file is what you need to
operate it without rediscovering the sharp edges.

## Run it

```bash
./scripts/up.sh                 # postgres + server + sequence repair + health check
./scripts/token.sh              # bearer token into $ARTEX_HOME/token.txt
./scripts/api.sh GET /api/tasks # sanity check
```

## Start a task

1. Write a brief from `briefs/TEMPLATE.md`. Include the proven facts you already have — every fact you
   hand over is a fact the agent does not spend money rediscovering.
2. `./scripts/task-create.sh "name" briefs/your-brief.md "goal in one sentence" api.host.com www.host.com`
3. `./scripts/findings.sh <id>` after ~10 minutes, `./scripts/monitor.sh <id> 900` for a live window.

## Operate it

- **Steer, do not restart.** `./scripts/steer.sh <id> note.md 10` inserts a priority fact; the planner
  re-prioritises within one round. Use it to correct a wrong conclusion, to reorder objectives, or to
  kill a dead-end line of investigation.
- **Pause instead of cancel** (`./scripts/task-control.sh <id> pause`) — pause keeps the graph and the
  spend history; cancel throws the thread away.
- **One account per worker.** Two intents sharing a login will fight over positions/balances and
  produce contradictory evidence.
- **Hand over a browser** for anything behind bot protection or an OTP flow: `./scripts/browser-up.sh`,
  log in once, and describe the CDP port in the brief (see `docs/PLAYBOOK-WEB.md` §3).

## Rules of evidence

- Treat only `confidence: observed` facts as reportable. `inferred` and `hypothesis` are leads.
- Re-verify every number yourself before it reaches a report. Agents over-claim: they have reported
  "DISPROVEN" from a one-market test and "PnL is updated" from a stale snapshot in the same hour.
- When a conclusion changes (a snapshot refreshes, a wider test lands), inject a correcting fact so the
  graph does not keep arguing with itself.
- Quote worker artifacts from `$ARTEX_HOME/data/tasks/<id>/` rather than summary prose.

## Budget

`./scripts/monitor.sh` shows tokens per task. DeepSeek with cache is cheap; other providers are not.
Set `max_tokens` sanely (`./scripts/profile.sh set 2 <model> high 8192`), keep concurrency low, and
pause a task that is looping.

## Never

- Never point a task at a host outside the engagement scope, or at infrastructure (Cloudflare, auth
  providers, DNS).
- Never run a task against production systems you are not authorised to test, and never let it create
  real-money transactions.
- Never present agent output as verified without checking it.
