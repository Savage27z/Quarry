<!-- Mirrored from the org Drive skill `webapp-bounty` so it travels with the repo. -->
<!-- description: How to run a web-app bug-bounty engagement the way this workspace does it — recon that maps the real API, client-trust hunting that finds payable bugs, evidence discipline that survives review, and handoff format. Use when starting a new web-app target, when a finding needs verifying before it is reported, or when another account picks up work mid-engagement.
-->

# Web-app bounty playbook

The method that produced the YeNo and if.market findings. Follow it in order; skip nothing in step 1,
because every later step is cheaper when the API map is real.

## 1. Map the target before touching it

```bash
# the SPA bundle is the API documentation nobody wrote
curl -sL https://TARGET/ -o index.html
grep -oE 'src="[^"]+\.js"' index.html            # entry chunk
grep -oE '"/api/[a-zA-Z0-9/_{}$.-]+"' bundle.js   # every route the client knows
grep -rhoE 'https://[a-z0-9.-]*TARGET[a-z0-9.-]*' src/ | sort -u
```

Record: API base, auth mechanism, token storage key, token lifetime, which routes are GET vs POST,
and which fields the client chooses (amount, price, size, status, id, timestamp).

Then confirm each route live — a route in the bundle may 404, and a 404 vs 401 tells you whether the
endpoint exists at all. `curl -o /dev/null -w "%{http_code}"` over a list is enough.

## 2. Get an authenticated session without fighting the UI

Two reliable patterns:

**Browser-backed (bot protection, OTP, embedded wallets).** Launch Chrome once with a persistent
profile and reuse the page over CDP; never create a fresh context, it loses the clearance cookie.

```js
const ctx = await chromium.launchPersistentContext(PROFILE, { executablePath: '/usr/local/bin/chromium',
  headless: true, args: ['--no-sandbox', '--disable-dev-shm-usage'] });
const page = ctx.pages()[0] || await ctx.newPage();
await page.goto(APP_URL);
const token = await page.evaluate(() => sessionStorage.getItem('api_token'));   // find the real key first
```

Find the storage key by grepping the bundle for `localStorage`/`sessionStorage` near the API client.

**API-only (email OTP).** A disposable mailbox plus the provider's own REST API beats the UI:

```python
POST https://api.mail.tm/accounts        {"address": "...@euploading.com", "password": "..."}
POST https://api.mail.tm/token           {"address", "password"} -> bearer for /messages
```

Rate limits are real (429 on account creation); back off 10s and retry, or reuse a mailbox you already
own. Never re-request an OTP you have already consumed.

## 3. Hunt where the money is

Ranked by what pays, learned the hard way:

1. **Client-trusted values.** Any amount, price, status, or identifier the client sends and the server
   persists or pays against. Test by sending an absurd but well-formed value and reading back the
   server's own accounting (`/users/me`, leaderboards, balances) — not the echo in the response.
2. **Gates vs validation.** When a bug stops working, find out *which* it is. A new precondition
   ("wallet not deployed", "KYC required") is not the same as server-side validation of the data.
   Run the same probe from an account that already passes the gate — the old account often does — and
   you learn instantly whether the data is still trusted.
3. **Cosmetic validators.** When a new error appears (`"txHash looks invalid"`), characterise it:
   send random 32-byte hex, zeros, uppercase, short, no-prefix. If random passes, the check is shape
   and entropy only, and everything behind it is unchanged.
4. **Metric accounting.** Leaderboards, prizes, promos, and quests are computed somewhere. Ask what
   the metric's inputs are and whether any of them is client-originated.
5. Authz: IDOR on ids in paths/queries, cross-user reads, role fields the client can set.
6. Replay/idempotency: identical requests replayed, nonce fields reused, status re-sent.

Deprioritise: login CSI, rate-limit tuning, and anything that needs a privileged account to matter.

## 4. Evidence discipline

- **Before/after state from the server**, not the mutation response. A 200 means nothing; the read-back
  means everything.
- **Two accounts.** A fresh account proves "no deposit, no KYC, no history". An old account proves
  whether a gate or the accounting changed.
- **Re-verify before you report.** Snapshots are cached (leaderboards often recalc every 15 minutes);
  a zero immediately after a write may just be a stale read.
- Never state a severity you cannot defend with a mechanism. If the fix landed, say so plainly — a
  retracted claim costs more than a modest one.

## 5. The gate every finding passes before you write a word

All seven must be yes. Any no kills the finding — not the write-up, the finding. Every minute spent
drafting something a triager rejects is a minute not spent finding a payable bug.

1. **Can I exploit this right now with a real request?** Write the exact HTTP request. No working
   request, no finding — code reading is a lead, not a bug.
2. **Does it affect a real user who took no unusual actions?** "The victim would need to…" with three
   preconditions is not a finding.
3. **Is the impact concrete — money, PII, account takeover, RCE?** "Technically possible" is not
   impact; "I read another account's balance" is.
4. **Is it in scope?** Check the exact host and endpoint against the program's scope page. A
   third-party service the target merely uses is out of scope.
5. **Did I check for duplicates?** Disclosed reports, changelog, prior write-ups.
6. **Is it off the always-rejected list?** If it is there and you cannot chain it into something
   worse, drop it.
7. **Would a tired triager at 5pm on a Friday call this a real bug?** Read your own report as that
   person. If the mechanism needs a paragraph of charity, it fails.

Then four fast gates before submission:

- **Reality (30s)** — confirmed with real requests, reproducible from scratch, evidence captured.
- **Impact (2min)** — you can state what an attacker does that they could not before, and there is a
  real victim.
- **Duplicates (5min)** — searched disclosed reports, the changelog, and the target's docs.
- **Quality (10min)** — title carries class, location, impact; repro is copy-pasteable; evidence
  shows impact rather than a 200; severity matches the program's own definitions; fix is one or two
  concrete sentences.

**Always rejected — never submit these:** missing CSP/HSTS/SPF/DMARC, security headers alone,
GraphQL introspection alone, banner or version disclosure without a working exploit, clickjacking on
non-sensitive pages, tabnabbing, CSV injection, CORS wildcard without credential exfiltration,
logout CSRF, self-XSS, open redirect alone, host header injection alone, SSRF that only resolves DNS,
missing rate limits on non-critical forms, session not invalidated on logout, concurrent sessions,
internal IP disclosure, mixed content, weak ciphers, missing cookie flags alone, autocomplete on
password fields.

Gate and rejected list adapted from `awarexone/Agentic-Bug-Hunter` (MIT), `skills/bug-bounty/SKILL.md`.

## 6. Reporting

```
Title        one line, mechanism + impact
Severity     and why it is that severity
Summary      3–4 sentences: what the client controls, what the server does with it, what it pays
Repro        numbered requests with real values, plus the read-back that proves it
Impact       which surfaces pay (boards, bonuses, withdrawals) and what an attacker gains
Fix          the specific check that belongs server-side
```

First contact: short, no exploit detail, names the area and asks who owns it. Send the full report
when someone replies. Never publish before the team has had a chance to respond.

## 7. Rules that are not negotiable

- Only accounts you created; never another user's data, funds, or sessions.
- No DoS, no brute force, no mass signup, no attacking infrastructure (CDN, auth provider, RPC).
- Stop at the first proof. One reproducible request beats a thousand speculative ones.
- If a target turns out to be clean, say so and move on — a tested negative is a result.
