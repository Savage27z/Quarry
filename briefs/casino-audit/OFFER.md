# Paid pre-launch audit — the offer

One page. Everything here exists to answer a founder's only question: *why should I trust you with
code I haven't shipped and $800 of runway?*

## What you sell

A **fixed-scope pre-launch security review** of a small team's Solidity and its web surface, delivered
in a written report they can hand to their own users, with a money-back guarantee if you find nothing
that matters.

**Scope rule: money loss only.** You are not selling code style, gas, or best practice — you are
selling "here is what can drain your bankroll, overpay a payout, or let one person farm your bonuses."
Say that in the first line of the pitch. It is the only promise a casino founder actually cares about,
and it makes the report shorter and the price easier to defend.

Not a "bounty". Not "I'll look for free and you decide later." A price, a scope, a deadline. Founders
buy certainty, not effort.

## The three packages

| | Scope | Time | Price |
| --- | --- | --- | --- |
| **Desk check** | One money path (deposit/withdraw, one game, staking), written report | 2 days | $300 |
| **Pre-launch review** | Every money path: game payouts, RNG, bankroll, bonus/referral logic, access control | 5–7 days | $800 |
| **Pre-launch + retest** | The above, plus a retest of fixes before they deploy | 8–10 days | $1,200 |

First three clients: take 40% off, and say so plainly ("first three at $180/$480 — I'm building a
track record"). Discounts read as honest; vagueness reads as fake.

## Why the giveaway first, and why it's not free work

Before quoting, spend 20 minutes on what they've already made public — their docs, their deployed
contract, their app bundle. Then open with one specific observation about *their* product:

> "Your withdraw path caps by `shares * pricePerShare` before updating state — if a fee-on-transfer
> token gets added the way your docs say it will, that's an accounting mismatch. Have you had anyone
> look at the vault before launch?"

That's the whole pitch. A founder who sees you read their code stops asking about credentials. One
observation, not a list, and never a working exploit — you're being useful, not scary.

## The message

DM, X, Telegram, Discord. Four sentences, no attachments, no PDF:

> Hey — saw you're launching [product] on [chain] next month. I do pre-launch reviews for small teams:
> one week, fixed price, written report you can show your users. I read your [contract/docs] and
> noticed [one specific thing]. Want me to send the scope doc?

If they ask for credentials: your two write-ups (sanitized) plus "both were found on live products,
both were fixed." If they ask the price, answer immediately — hesitating over a number reads worse
than the number.

## What makes the sale close

- **Fixed price.** Open-ended work is a purchase order, and small teams don't write those.
- **Deadline with a date.** "Report by Friday 6pm" beats "within a week".
- **Money back if nothing material.** Removes their downside; costs you nothing when your work is real.
- **50% up front, 50% on delivery**, or full amount in escrow. Never deliver the report before the
  first half lands — that is the single most common way this work goes unpaid.
- **A report they can publish.** Sanitized, no exploit code, written so their users understand it. That
  is worth as much to them as the findings.

## Red flags that mean don't take the job

- Anonymous team with no repo access and a "launching in 48 hours" timeline — they want a rubber stamp.
- They ask for the report *before* payment.
- The product is a fork of something with a public exploit and they don't want to hear about it.
- Payment in their own token. Cash or stables only, half up front.

## The honest version of your position

You are not a firm and shouldn't pretend to be. What you are is someone who found a real accounting
exploit on a live product and a real leaderboard exploit on another, wrote both up properly, and can
do it again on their code in a week. Say exactly that. Small founders distrust agencies and trust
individuals who show their work.
