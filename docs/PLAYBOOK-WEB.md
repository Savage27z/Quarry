# Playbook — running a web-app engagement

What actually works, learned from two full engagements (a trading site and a markets product).

## 1. Before you start ARTEX

Do an hour of manual recon first. ARTEX is at its best when the brief already contains proven facts:
the API base, the auth mechanism, a couple of endpoints that work, and the one or two hypotheses you
want hammered. A brief that says "audit this site" produces expensive wandering.

Minimum to collect by hand:

- API base and how auth works (cookie? signed payload? bearer?).
- The 10–20 endpoints the app really calls (open devtools on each screen, or read the client bundle).
- One working request per critical surface, with the response shape.
- Where money/PnL/reputation is computed, and which field the client can influence.
- **Any authenticated browser session you can hand over** (see §3).

## 2. Writing the brief

`briefs/TEMPLATE.md` is the shape. The parts that matter:

- **Environment**: hosts, API base, how to authenticate, where the browser is.
- **Proven facts**: state them as facts and say "do not re-derive". This is what stops the agent
  burning a third of its budget reproducing your recon.
- **Objectives, ranked**: three to six, each phrased as prove-or-disprove, each with the evidence
  you want (request, response, before/after state).
- **Rules**: what is off limits, and the kill criterion ("stop after 3 variants of a dead end").

## 3. Handing over an authenticated browser

For any app behind Cloudflare, an embedded wallet, or an OTP flow, the cheapest path is a live browser:

```bash
./scripts/browser-up.sh            # Chrome with CDP on 61992, persistent profile
# log in once by hand (or let a Playwright script do the OTP), solve any challenge
```

Then write in the brief:

> Chrome with a persistent session runs on this machine with remote debugging at
> `http://127.0.0.1:61992`. Use `chromium.connectOverCDP('http://127.0.0.1:61992')`
> (playwright-core is at `/workspace/yeno-audit/pw/node_modules`), **reuse the existing page** — a new
> context loses cookies and hits the bot wall. In-page `fetch(url,{credentials:'include'})` keeps the
> short-lived access token fresh while the tab is alive.

Two caveats worth writing down for the agent: if the page shows "Just a moment", it needs a human
click on the Turnstile checkbox; and if a second worker opens the same account it will fight the
first one over positions. Assign one account per worker in the brief.

## 4. Steering

Watch `findings.sh` for the first 15 minutes. Three things go wrong and each has a cheap fix:

| Symptom | Fix |
|---|---|
| Chasing the wrong surface (e.g. split/merge instead of leaderboard) | `steer.sh` a fact: "highest priority: <what matters>, deprioritise <what doesn't>" |
| Over-claiming ("DISPROVEN" after a narrow test) | `steer.sh` a fact quoting the counter-evidence and the wider test to run |
| Stale conclusion after new data | same — quote the new numbers and say the old fact is superseded |

A steering note is one short paragraph. Summary line = the instruction, body = why and what evidence
to produce.

## 5. Reading results

`findings.sh <task>` prints promoted findings first, then the newest facts. Facts carry a confidence
(`observed`, `inferred`, `hypothesis`) — **only treat `observed` as reportable**, and re-verify the
number yourself before it goes in a report. Agents will happily report a 1:1 relationship that turns
out to be a stale snapshot; a 30-second API call settles it.

Workers leave their scripts and raw output under `data/tasks/<task>/i<node>/`. When you write the
report, quote from there rather than from the summary text.

## 6. Stopping

- `task-control.sh <id> pause` — keeps the graph, stops spending.
- Task completes itself when all goals are `met`/`exhausted`; check `findings.sh` before assuming.
- `down.sh` — stop the server. `down.sh --all` also stops postgres (state is on disk, nothing is lost).
