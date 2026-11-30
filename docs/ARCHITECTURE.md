# How ARTEX works

ARTEX is a single Go binary that runs an autonomous exploration loop over a target you scope.
Understanding four things is enough to drive it.

## 1. Processes

```
docker: artex-pg (postgres :55432, db artex_kit2)
artex binary  (:8899)  -- HTTP API + embedded SPA + worker pool (default 3 workers)
  workers  --> LLM provider (per llm_profiles row)
           --> tool sandbox: Bash, Write/Read, HTTP, browser (via CDP), traffic proxy
```

The binary embeds its own UI at `/`, but you almost never need it: everything is reachable over
`/api/*` with the bearer token.

## 2. The graph

Each task owns one **exploration**. Nodes in `exploration_nodes`:

| kind | meaning |
|---|---|
| `goal` | what to establish; has `state` (`open`, `met`, `exhausted`) |
| `intent` | one concrete experiment, claimed by a worker (`running`, `done`, `exhausted`) |
| `fact` | durable knowledge, `payload->>'summary'` + `detail` + `confidence` |
| `finding` | promoted, reportable issue; also mirrored into the `findings` table |

The planner wakes on every graph change, reads goals/facts, and emits new intents via the LLM.
Workers claim intents, run their tool loop, and write back facts. When every goal is `met` or
`exhausted`, the task completes itself.

Because the planner re-reads the graph each round, **steering is just inserting a fact with a high
`priority`** — see `scripts/steer.sh`. This is the single most useful control you have: a short
correction fact ("your η estimate only holds for 1-tick books; redo it on wide spreads") turns the
whole task around within one planning round.

## 3. Scope

`task_scope` (via `/api/tasks/{id}/scope`) limits which hosts the agent treats as in-scope. With no
scope rows the seeder logs "cannot resolve target host" and creates no assets, so the agent wanders.
Always register the API host and the app host before letting it run.

## 4. Money

Every LLM call is recorded in `llm_usage` (input/output/cache tokens) and `llm_records`. Cost is
dominated by input tokens per call, which is dominated by how much evidence the agent stuffs into
context. DeepSeek's prefix cache makes long runs cheap (a dense hour cost well under $0.30); other
providers will not be nearly as forgiving. `scripts/monitor.sh` prints the running totals.

## Lifecycle of one experiment

```
goal  -->  intent  -->  (worker tool loop)  -->  fact(s)  -->  maybe finding
                                  |
                                  +--> data/tasks/<task>/i<node>/ (scripts, screenshots, evidence)
```

Artifacts under `data/tasks/` are the audit trail: every worker keeps its scripts and raw output
there, which is what you quote in a report.
