# Running ARTEX with Capy subagents as workers (no model key)

Written 2026-12-03 for the next Capy account. Read `HANDOFF-NEXT-ACCOUNT.md` first.

---

## The constraint that shapes this

ARTEX was built to call an LLM itself: it plans a goal graph and spawns "worker intents", each of which
is an LLM turn against a provider key stored in Postgres (`llm_profiles`). **Capy cannot sit behind that
interface.** Capy's API (`https://api.capy.ai/api/v1`) orchestrates threads, projects and automations —
it exposes no `/chat/completions`, and "custom endpoint" in Capy settings routes *outward* to a provider,
not inward. So you cannot point ARTEX at Capy and have it call models.

What you can do, and what this document describes, is invert it: **Capy becomes the planner and the
workers, ARTEX becomes the task graph and the findings ledger.**

```
        Capy thread (planner + dispatcher)          <- you, running on Capy credits
            |                    ^
            | spawns             | reads results
            v                    |
    Subagent 1..N (workers)  ---->  ~/.capy/work/artex/findings/*.json
            |                              |
            | work on target repo          | ingested
            v                              v
        Foundry / curl / browser      ARTEX Postgres (graph, findings, ledger)
```

## What you keep and what you lose

**Keep:** the goal graph, intent decomposition, the findings ledger with severity and status, the
`findings.sh` / `monitor.sh` / `steer.sh` operational scripts, the audit trail in Postgres. All of that
is genuinely useful for a multi-file audit and it costs nothing to keep.

**Lose:** autonomous self-direction. ARTEX will no longer invent the next intent on its own, because
inventing intents was the LLM's job. The thread must supply the decomposition. In practice, for a
money-loss audit that is fine — you decompose by money path (payout math, RNG, bankroll, token
accounting, bonus logic, access control), which is a better decomposition than the engine picks anyway.

State this honestly to the person: this is "ARTEX as a task store driven by Capy", not "ARTEX running
autonomously on Capy".

## Setup, in order

```bash
# 1. engine + database
docker start artex-pg                                  # db artex_kit2 on port 55432
/workspace/artex-run/artex -addr :8899                 # engine (binary also in ~/quarry/engine)

# 2. token
~/quarry/scripts/token.sh                              # prints the bearer token for the API

# 3. a task = target + scope + rules
~/quarry/scripts/task-create.sh                        # writes the goal file and creates the graph

# 4. watch
~/quarry/scripts/monitor.sh                            # open intents, findings, spend
```

No `llm_profiles` row is needed for any of the above. The engine runs; it simply has no model to call.

## The dispatch loop (the part that replaces the model)

For each open intent, the Capy thread does:

1. Read the intent from the graph (`psql` against `artex_kit2`, or the engine's HTTP API).
2. Spawn one subagent with `tools.subagent.create`:
   - `machine: "shared"` for read-only intents (exploring, mapping, ranking), so it sees the working
     tree exactly as it stands and costs no checkout time.
   - `machine: "fresh"` for anything that writes: each worker gets its own machine and its own
     checkout, so commits cannot collide with each other or with you mid-edit.
3. The prompt carries four things and nothing else: the intent in one sentence, the exact repo path on
   that machine, the money-loss scope (classes 1–9 from `TARGETS.md`), and the definition of done — a
   working Foundry test or a reproducible HTTP request, written to
   `~/.capy/work/artex/findings/<intent-id>.json` as `{intent, class, mechanism, proof, severity}`.
4. Collect the result, ingest it into Postgres, mark the intent done or failed.
5. Stop when the open set is empty, or when spend crosses the budget the person set.

Hard limits to design around: **8 concurrent subagents** per thread by default, and a subagent that
only reads should still be told not to run `install_tools.sh`-style sweeps (nuclei, subfinder) against a
single JS app — it is noise, and on a casino the interesting surface is the money contract.

## Cost, measured against the model table

A subagent turn is a full Capy turn: model system prompt plus the work. With prompt caching on
`deepseek-v4.1-flash` that is roughly **$0.005–$0.02 per subagent task**; a 60-intent sweep lands
somewhere between $0.30 and $1.20. That is cheaper than the old ARTEX loop was against a paid provider,
because Capy's cached reads are effectively free and you are no longer paying for the engine's idle
planning turns.

What it is not: free. Every spawn bills. Set a budget before the sweep and stop at it.

---

# Model recommendation

Prices are Capy API USD per million tokens, input / output / cache-read.

## Default: `deepseek/deepseek-v4.1-flash`

$0.30 / $1.20 / $0.006. This is the workhorse and the current thread model. Reasoning modes none|low|high|max. For reading a codebase, ranking money paths, and writing Foundry tests it is the best
quality-per-dollar available, and its cache-read price means a long audit context costs almost nothing
after the first turn.

## Cheaper, still usable for bulk reading

| Model | Price | Use it for |
| --- | --- | --- |
| `tencent/hy4-flash` | $0.07 / $0.281 / $0.003 | Volume sweeps: extract every external function, list money knobs, summarize files |
| `nvidia/nemotron-3.5-lightning-30b-a3b` | $0.07 / $0.20 / $0.04 | Cheap classification of findings into money-loss classes |
| `google/gemini-3.8-flash` | $0.75 / $3.75 / $0.075 | Long-context reads when a repo is too big for one prompt (not cheap, but 1M-token reads) |
| `claude/haiku-5-5` or `openai/gpt-6-luna` | $0.10 / $0.50 / $0.01 | A sharper cheap worker than flash for reasoning, at a third of the price of the next tier up |

## Escalation, only for the one thing that matters

| Model | Price | Use it for |
| --- | --- | --- |
| `anthropic/claude-sonnet-5-5` | $2 / $10 / $0.10 | The hard exploit: when flash has the surface mapped but cannot complete the attack path |
| `openai/gpt-6.2-sol` | $2 / $10 / $0.10 | Second opinion on whether a finding is real and payable |
| `anthropic/claude-opus-5-5` | $4 / $20 / $0.20 | One harness only — the final PoC that decides whether you get paid |

## The rule

Run the sweep on flash. When a candidate survives the validation gate and still needs a working attack,
spend the escalation budget on **that single intent** — never on the sweep. A 60-intent pass on flash
plus two escalated PoCs costs about a dollar; running the whole sweep on sonnet costs twenty.

## Practical setting for a new thread

Model `deepseek/deepseek-v4.1-flash`, reasoning `high`. It is the same configuration this handoff was
written on, it handles Solidity and Foundry well, and at $0.006 per million cached tokens a long audit
session stays affordable on a $15 balance.
