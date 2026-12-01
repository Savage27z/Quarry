# AgentWallet (hifriendbot.com) — bounty brief

Authorised: public bug bounty on AgentWallet, a self-custody wallet for AI agents built by HiFriendbot.
Tiers: **$50 low · $150 medium · $500 critical**, paid in USDC on Base. Report to
`security@hifriendbot.com`, first valid report wins, do not disclose publicly until they have had a
reasonable opportunity to fix. Severity is their call — so the write-up has to make the impact obvious
rather than assert it.

If something here touches real funds or another person's wallet, stop and report instead of exploiting.

## What the product is

- `https://hifriendbot.com/wallet/` — the wallet app (hash-routed SPA; `#security` holds the bounty page).
- Self-custody: keys live with the user, the agent signs on their behalf within limits.
- Mentions **x402**, the HTTP-402 payment protocol — so there is a machine-payment path where an agent
  pays for resources automatically. That is the most interesting surface on the whole product.

## Recon to do first (nothing here is confirmed — verify before trusting)

1. Find the real app bundle. The marketing page is WordPress; the app is hash-routed under `/wallet/`.
   Load it in a browser and pull every JS chunk from the network panel, or grep the page for the app
   entry. Everything after this depends on having the real bundle.
2. Enumerate the API: `grep -oE '"/api/[a-zA-Z0-9/_-]+"'` across the chunks, plus every absolute host.
   Confirm each route live and record status codes.
3. Map the auth model: how a session is created, where the token lives (localStorage / sessionStorage /
   IndexedDB), its lifetime, and whether a signed challenge is required for sensitive actions.
4. Map key custody: is the private key encrypted client-side (KDF + params), stored where, and what
   unlocks it? Can it be exported, and is export gated behind re-auth?

## Where the money is, in priority order

1. **Signing authorisation.** Anything that makes the wallet sign something the user did not intend:
   transaction fields the client chooses (recipient, amount, chainId), domain/chain separation in the
   signing payload, replay of a signed message, a signature request that does not bind to the request
   the user approved. Crypto wallets die here.
2. **x402 payment path.** Amount, payee, and settlement asset on an automatic payment. Test whether any
   of those is client-supplied and unverified, whether a 402 response can be spoofed or reused, and
   whether an agent's spend limit is enforced server-side or only in the UI.
3. **Spend limits / agent permissions.** If the product lets a user cap what an agent can spend, test
   the cap against: token decimals, per-transaction vs cumulative accounting, concurrent requests,
   and asset substitution (a cheap token counted as an expensive one).
4. **Key storage and encryption.** Weak or absent KDF, key material in a place a script from another
   origin can read (XSS → key theft is the $500 category), export/import without re-auth, backup
   endpoints that return key material.
5. **Authz on wallet objects.** IDs in paths, cross-account reads of balances/history/transactions,
   role or owner fields the client can set, session tokens that survive logout or password change.
6. Rate limits on signing and export endpoints — relevant only if bypassing them enables one of the above.

## Method

Follow the `webapp-bounty` skill in this workspace: map, then session, then client-trust hunting, then
evidence. Two things that matter most here:

- **Prove impact with server-side read-back**, not the mutation response. For a wallet, that means the
  signed payload, the resulting state, and the balance delta.
- **Never test against someone else's wallet or with real funds.** Create your own account, use testnet
  if the product supports it, and keep any funded amount to dust.

## Deliverable

One report per finding: title, severity with the mechanism behind it, four-sentence summary, numbered
repro with real values, impact (what an attacker gains and who loses funds), and the specific check
that belongs server-side. Send to `security@hifriendbot.com`; do not post publicly.

Banked context from earlier engagements in this workspace: the YeNo and if.market reports, the
`webapp-bounty` skill, and Quarry (`ARTEX_HOME`) for automated deep exploration if the target deserves
it — but note ARTEX needs a funded LLM key, so start manual.
