# STATUS — bahtzang-trader
Last updated: 2026-11-30
TL;DR: Two paper-money trading strategies, Conservative and Aggressive, have been running since November 10, and the 12-week test clock is ticking. Next is watching the first cycles and Friday reports, and Jimmy reviewing the playbook PR.

## What it is
A personal AI trading experiment, not a product. Claude makes buy/sell/hold calls on an Alpaca paper account (no real money yet), with a web dashboard. The rulebook is the trading charter (`docs/product/trading-charter.md`). The goal is to pass the Phase G gate (at least 12 weeks, at least 30 trades, beat SPY after costs) to earn a $200 live trial. A forex backtest tool is kept separate from the trading pipeline.

## Stack & hosting
- Frontend: Next.js 14, React 18, TypeScript, Tailwind.
- Backend: FastAPI, SQLAlchemy, Anthropic SDK, APScheduler, alpaca-py.
- Supabase for login and the Postgres database.
- Railway, two services (`backend/` and `frontend/`). DNS at Squarespace.
- GitHub Actions runs the backend and frontend tests.

## URLs
- https://www.bahtzang.com
- Backend: https://bahtzang-backend-production.up.railway.app

## Shipped recently
- 2026-11-09: Account-wide circuit breaker retired; stop fills dated correctly.
- 2026-11-09: Conservative and Aggressive strategies launched ($10k paper each).
- 2026-11-09: Stocks only; crypto turned off.
- 2026-11-09: Cost tracking, plus a weekly report vs SPY after costs.
- 2026-11-09: Per-portfolio safety limits: holdings cap, daily buy cap, loss halts, -15% hard stop.
- 2026-11-09: Sells exempt from the cooldown and weekly cap.
- 2026-11-09: Risk engine: every buy sized for at most 1% loss, with a broker-held stop reconciled each run.
- 2026-11-09: Broker-held stops fixed: good-till-canceled instead of day orders.
- 2026-10-19: Feature inventory on the docs board.
- 2026-09-12: Standard local ports 3070/4070; PORTS.md retired.

## In progress
- Conservative and Aggressive began trading 2026-11-10; the 12-week gate clock is running.
- Playbook PR (#56, `setup/playbook`): adds the playbook rules to CLAUDE.md, `docs/decisions.md`, the spec template and `docs/setup-plan.md`, plus this STATUS.md handoff. Docs only; awaiting Jimmy's review.

## Open issues / blockers
- About 16 positions (~$17.6k) from earlier tests have no owning portfolio. What to do with them is undecided.
- Several safety settings are saved but never read (see the feature inventory).
- Stale docs: the generated "Next 3 to-dos" and `roadmap.md` / `todos.md` (2026-07-22) still list risk-engine work that has shipped.
- `todos/102` (low priority): bar-cache coverage-check polish.
- No end-to-end browser tests; Playwright is not installed (plan in `docs/setup-plan.md`).

## Next up
1. Watch the first cycles and the Friday reports.
2. Risk engine follow-ups: trailing-stop ratchet, heat/sector caps.
3. Clean paper window, now Conservative/Aggressive.
4. Paper-to-live transition ($200).
5. Retroactive specs for features already built.
6. Trend-following strategy (Phase H). Per-user data isolation is parked.

## Recent decisions
- 2026-11-30: Playbook folder rules adapted to the existing feature packages, not a new `/shared` folder. Why: the repo already enforces feature isolation with a test.
- 2026-11-30: `docs/decisions.md` is an index to the existing decision log and ADRs. Why: two logs drift apart.
- 2026-11-09: Charter simplified to two Claude strategies. Why: unknown.
- 2026-11-09: Account-wide circuit breaker replaced by per-portfolio limits. Why: it switched off every portfolio on an account-level drop, sent no alert, and duplicated the per-portfolio halts.
- 2026-11-09: The risk engine, not Claude, sets trade quantity. Why: every buy must be sized for at most 1% loss.
- 2026-11-09: Crypto off; Pools A/B/C dropped. Why: Alpaca's tradable OTC list is foreign blue-chip ADRs, and the current data plan can't price OTC.
- 2026-10-19: Phase G gate changed from "zero losing weeks" to "beat SPY after costs". Why: unknown (approved by Jimmy).
- 2026-10-19: Test 5 stopped at -9.3% vs SPY +3.0%; experiment reset. Why: it was losing to the index.

## Needs Jimmy
- Review and merge the playbook PR #56. Note: `npm run docs:refresh` was not run on that branch, so generated docs may lag.
- Decide what to do with the ~16 orphaned test positions (~$17.6k).
