# Handoff — next Capy account

Written 2026-12-03 by the thread that ran YeNo, if.market, JPYdf, Enclaus and the Quarry kit.
Read this top to bottom before doing anything. It is the strategic state, not a tutorial.

---

## 1. What this operation is

The person is a solo security researcher (Idris / Gtag) with strong Foundry and web-app skills and a
very small budget. He does not want "bug bounty" as a hobby — he wants money. Every decision here
follows from that: **pick targets where someone else is already holding the money.**

What has already happened, so you do not repeat it:

| Engagement | Outcome | Where the work lives |
| --- | --- | --- |
| **YeNo** (yeno.market) | Real volume-inflation bug, reported, **fixed**, paid **$0** (no bounty program) | `~/.capy/work/yeno/report.pdf` |
| **if.market** (beta) | Leaderboard self-trade exploit, pre-contest review delivered, team responded, no payment yet | `~/.capy/work/ifmarket/PRECONTEST-REPORT.md` |
| **JPYdf** (Guardian contest) | Full 38-file sweep, no new Critical/High, 16 Foundry PoCs, 173 tests green. Paused | `~/.capy/jpydf/` |
| **Enclaus** | Private exploit-task market on Robinhood Chain, worker set up and running, no task taken yet | `~/.capy/work/enclaus/` |
| **Quarry** | ARTEX engine packaged for reuse, public repo | `github.com/Savage27z/Quarry`, `~/quarry` |
| **AgentWallet** | Brief written, not started. $50/$150/$500 USDC, private reports | `~/quarry/briefs/agentwallet.md` |

**The lesson from YeNo is the strategy:** finding a real bug is not the bottleneck, getting paid is.
Choose money that is contractually committed — a prize pool, an escrow, a published bounty, a signed
audit fee. Never again do weeks of work against "maybe they'll pay".

---

## 2. The current business: paid pre-launch audits for small casinos and perps

The pitch is **money-loss only**. Not code quality, not gas, not best practice. Scope: what can drain
the bankroll, overpay a payout, or let one person farm bonuses. That promise is short, it is what a
casino founder actually fears, and it is what the person is provably good at.

Full sales kit — read all three before contacting anyone:

- `~/.capy/work/gamblefi-audit/OFFER.md` — pricing ($300 desk check / $800 full review / $1,200 with
  retest), the 40%-off first-three-clients ladder, payment terms (50% up front, never deliver before
  the first half lands, money back if nothing material), red flags.
- `~/.capy/work/gamblefi-audit/OUTREACH.md` — where targets come from (testnet deployers, launchpad
  cohorts, Telegram rather than X, audit-firm overflow, post-incident, fork launches) and the weekly
  rhythm.
- `~/.capy/work/gamblefi-audit/TARGETS.md` — the live list, ranked by money at risk, with the
  money-loss class taxonomy and what each class' proof looks like.

### The target rule that took a correction to learn

Rank by **TVL at risk**, not by "small enough to be unaudited". A casino with $77 of TVL has nothing to
lose and no budget; a casino with $500k has both. The sweet spot is **$50k–$500k**: real bankroll, no
top-tier firm hired.

Live top of list (2026-12-03): Ape Church ($525k, ApeChain), B-Lucky ($178k, BNB), Suigar ($160k, Sui),
SomniaX Perps ($489k), Nova Markets ($320k), Tapir ($46k).

### The money-loss classes, in the order they actually pay

1. Payout math — multiplier vs win probability, decimal scaling, integer truncation.
2. RNG — timestamp/blockhash/prevrandao as the outcome, repeated server seed, dodgeable reveal window.
3. Resolve-then-cancel or double claim — the player sees the outcome before it is final.
4. Bankroll insolvency — bet accepted without locking payout, max win above reserve.
5. Token accounting — fee-on-transfer/rebasing credited 1:1, withdraw pays more than credited.
6. Bonus and referral farming — one person, many accounts, self-referral loops.
7. Money knobs — who can set multipliers, fee recipient, pause withdrawals, move the bankroll.
8. MEV on resolution — only when the contract makes it profitable.
9. Manipulable price input — crash/dice priced off a spot pool a flash loan moves.

Every finding must pass the validation gate in the `webapp-bounty` skill (org Drive) before anyone
writes a report. Q1 is the killer: no working request or Foundry test, no finding.

---

## 3. The other live channels, in priority order

1. **Contests with funded prize pools** — Code4rena, Sherlock, Cantina, Hats. The sponsor pays in
   before the contest opens, so a correct finding is a guaranteed payment. The person's JPYdf work is
   exactly contest-shaped. This is the fastest route to a first real payment.
2. **Enclaus** — sealed exploit tasks, money in escrow before you start, paid on a signed verdict from
   an Intel TDX arbiter. Small ($8 average, $50 pilot cap) but near-zero competition. The worker is
   already set up: `~/.capy/work/enclaus/`, burner wallet `0x91f4eeAb6D641796F684384ad60d17540bc0F5fc`,
   `node enclaus.mjs status` to check, `.mjs watch` to poll.
3. **AgentWallet** — $50/$150/$500 USDC, private. Not started.
4. **Paid audits** — the business to build, per section 2.

Do **not** spend time on: stuck-funds recovery (four filters kill almost everything, and moving funds
without written permission is theft), small-TVL casinos (nothing at stake), or old engagements whose
teams already fixed the bug.

---

## 4. Budget reality

The person funds Capy in small amounts and cannot subsidise exploration. Rules:

- Never top up anything without being asked. He has said no to API top-ups when broke.
- Prefer the cheapest capable model for bulk work — see `ARTEX-CAPY-WORKERS.md` for the table.
- Do not run autonomous loops that bill per turn without telling him the cost per hour first.
- Every expensive step should have a decision point in front of it.

---

## 5. Hard rules that do not change

- Only accounts you create. Never another user's data, funds, sessions, or infrastructure.
- Never move funds out of a contract you do not own, even "to return them". Prove the route, contact
  the owner, get a signed agreement.
- Do not publish findings on a live product before the team has responded.
- No DoS, no brute force, no mass signup.
- Stop at the first proof. One reproducible request beats a thousand speculative ones.
- Secrets never go into a repo. Tokens, cookie jars, and keys stay in `~/.capy/work` and out of git.

---

## 6. Files worth reading in the first ten minutes

- `~/.capy/work/HANDOFF.md` — the older technical handoff (YeNo/if.market/JPYdf detail).
- `~/quarry/docs/PLAYBOOK-WEBAPP-BOUNTY.md` — the method, including the validation gate.
- `~/.capy/work/gamblefi-audit/*` — the sales kit and target list.
- `~/.capy/work/enclaus/README.md` — the working worker.
- Org Drive skills `webapp-bounty` and `quarry` — same content, auto-loaded in this organisation.

---

## 7. What to do first

Ask the person which of these he wants to spend on, then:

1. **If money this month:** pick one contest with a funded pool and a small scope, sweep it
   differentially, write the PoC, submit. Two or three a month is the income.
2. **If building the business:** pull Ape Church or B-Lucky's verified contract, find one specific
   money-loss observation, and send the opening message from `OFFER.md`. One researched message beats
   twenty templates.
3. **Free either way:** leave the Enclaus watcher enabled so a sealed task is caught the hour it lands.
