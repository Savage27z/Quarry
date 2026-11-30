# <TARGET> — engagement brief

One line on what this is and who authorised it.

## Environment
- App: https://app.example.com
- API: https://api.example.com/api/v1
- Auth: <cookie name / signed payload / bearer>; token lifetime <n> minutes
- Browser: Chrome on this machine with a live session, CDP at http://127.0.0.1:61992
  (reuse the existing page over connectOverCDP; a new context hits the bot wall)
- Accounts: <id, email, role> — one account per worker; state which is which

## Proven facts (verified by hand — do not re-derive)
- <endpoint> returns <shape>; <field> is client-controlled and <what the server does with it>
- <auth quirk>, <rate limit>, <gotcha that cost you time>
- <what you already tried and what happened>

## Objectives, ranked
1. <PROVE OR DISPROVE X>. Evidence required: exact request, exact response, before/after state.
2. <...>
3. <...>

## Rules
- Stay inside these hosts: <list>. No DoS, no brute force, no mass signup.
- State-changing probes must be reversible and limited to the listed accounts.
- Stop after 3 variants of a dead end; move on and say why.
- Record every conclusion as a fact with request/response and why it matters.
