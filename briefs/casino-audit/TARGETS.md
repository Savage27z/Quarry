# Target list — sourced 2026-12-03 from DefiLlama's protocol index

Filter used: category `Luck Games` / `Gaming` / `Derivatives` / `Prediction Market` / `Launchpad`,
listed in the last 60 days, ranked by TVL. Small-but-non-zero TVL is the sweet spot: they have real
users' money at stake and no budget for a top-tier firm.

## Ranked by money actually at risk (corrected 2026-12-03)

The first version of this list ranked by "small but non-zero TVL", which was the wrong instinct: a
casino with $77 of TVL has nothing to lose and no budget. The sale lives at **$50k–$500k TVL** — enough
bankroll that one exploit is a real loss, small enough that nobody hired a top-tier firm.

| # | Project | Category | Chain | TVL | Contact | Angle |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | **Ape Church** | Luck Games | ApeChain | $525k | `ape.church` | Biggest casino bankroll on a young chain; a bankroll-solvency or payout bug is a five-figure loss |
| 2 | **B-Lucky** | Luck Games | BNB | $178k | `b-lucky.gg` | Established BNB casino, real deposits, house-edge math is worth money to them |
| 3 | **Suigar** | Luck Games | Sui | $160k | `suigar.com` | Move-based, less-reviewed ecosystem, product markets itself on payouts |
| 4 | **EtherFlip** | Luck Games | Ethereum | $1.15M | — | The largest; likely already reviewed, so pitch a second opinion or a specific class only |
| 5 | **SomniaX Perps** | Derivatives | Somnia | $489k | `somniax.io` | Perps with a fresh oracle setup — manipulable price input plus liquidation math |
| 6 | **Nova Perps** | Derivatives | Arbitrum | $320k | `nova.markets` | Same class, more mature chain, more users at risk |
| 7 | **Tapir** | Derivatives | Base | $46k | — | Mid-size, actively growing, cheap first engagement |
| 8 | **Thaw** | Luck Games | Hyperliquid L1 | $8.4k | `thaw.bet` | Small but real product; sell the retest package |

## Pipeline — pitch last, or not at all

Everything under ~$10k TVL: CoinLotto ($8.0k), Roulana ($6.5k), Biribi ($2.1k), Kalos Fate ($1.9k),
Reinvote ($77), Chance ($88), EL-Casino ($2), Wagyu ($0), StonkDrop ($0). These are practice targets and
DM practice, not revenue. Reinvote was checked on 2026-12-03: contract
`0x5c215b9cc4C3F6E8d5f107aad8597f47dA0746C9` on Arbitrum has 18.5 kB of bytecode, 10 transactions
total, 0 ETH balance and a $77 pool — real code, no money in it. CoinLotto has no Base contract verified
under that name.

## Second wave

| Project | Category | Chain | TVL | Listed | Contact |
| --- | --- | --- | --- | --- | --- |
| Wagyu Coinflip | Luck Games | — | $0 | 2026-10-28 | `@PerpetualCow` |
| StonkDrop | Luck Games | — | $0 | 2026-10-29 | `@stonkdrop` |
| Chance | Gaming | Robinhood Chain | $88 | 2026-10-06 | `@Chancedotfun` |
| EL-Casino Rooms | Luck Games | Robinhood Chain | $2 | 2026-10-06 | `@elcas_casino` |
| Kalos Fate | Luck Games | Elysium Kinetiq | $1.9k | 2026-11-10 | `@kalosfun` |
| PFWA Sherwood | Gaming | Robinhood Chain | $7 | 2026-10-15 | `@pfwafun` |
| Lumina Perps | Derivatives | BNB | $12.7k | 2026-11-29 | — |
| ZEUS | Derivatives | Base | $2.9k | 2026-11-29 | — |
| Tapir | Derivatives | Base | $45.6k | 2026-11-25 | — |
| Bust | Derivatives | Solana | $606 | 2026-11-24 | — |
| Defiance Perps / Predictions | Derivatives + Prediction | Robinhood Chain | $0 | 2026-12-02 | — |
| Parchment | Derivatives | Sui | $24.8k | 2026-11-11 | — |

Bigger names worth a punt once there are references: Ape Church ($525k, ApeChain), Suigar ($160k,
Sui), B-Lucky ($178k, BNB), EtherFlip ($1.1M, Ethereum), Thaw.

Robinhood Chain is crawling with two-week-old launchpads and casinos — 14 appeared in the last 60 days
alone. That is the least-audited, fastest-moving cohort on the list.

## The money-loss checklist that sells

Scope rule: **only bugs that move money.** A finding earns its place if you can name the deposit that
leaves, the payout that overpays, or the account that farms a bonus. Code quality, gas, and style are
out of scope and say so up front — it makes the report shorter and the price easier to defend.

Ordered by how often it is actually real on a small casino:

1. **Payout math.** Multiplier versus win probability, decimal scaling, integer division truncation.
   The demo is a Foundry test: place the bet N times with a forced outcome and show expected value
   above zero for the player. This is the single most common real bug and the easiest to prove.
2. **RNG.** `block.timestamp`/`blockhash`/`prevrandao` for the outcome, a commit-reveal where the
   server seed repeats, a reveal window the house can dodge, or a player-influenced seed. Demo: predict
   the outcome in a local fork and win every bet.
3. **Resolve-then-cancel, or claim twice.** Any path where the player sees the outcome before the game
   is final and can cancel, refund, or double-claim. Demo: reveal, cancel, keep the stake.
4. **Bankroll solvency.** A bet accepted without locking the payout, or a max win larger than the
   reserve. Demo: place one bet with `msg.value` at the cap and show the contract cannot pay.
5. **Token accounting.** Fee-on-transfer or rebasing tokens credited 1:1, withdrawal sending more than
   was credited, share price moved by a donation. This is the exact class proven on YeNo — a credited
   balance that never corresponded to held assets.
6. **Bonus and affiliate farming.** Signup bonuses, rakeback, referral trees, free spins. Who can mint
   them, and can one person hold many accounts. The if.market class: value manufactured by one party
   acting as both sides.
7. **Money knobs and access control.** Who can set multipliers, change the fee recipient, pause
   withdrawals, or move the bankroll. A hot EOA key on any of those is a finding about the bankroll,
   not about style.
8. **MEV on resolution.** Outcome visible in the mempool before settlement, so a bet or cancel can be
   front-run. Only report when the contract makes it profitable, not when it is theoretical.
9. **Manipulable price input.** Crash and dice games priced off a spot DEX pool that a flash loan can
   move. Demo: fork the pool, move the price, show the payout.

## How to use this list

Do not send ten DMs at once. Pick two, do the 20-minute free look on each (read their app bundle or
their verified contract), and send the message from `OFFER.md` with one specific observation. Two
well-researched messages outperform twenty templated ones, and every reply teaches you which hook works.
