---
id: DOC-058
type: plan
status: draft
phase: null
owner: james
tags: [testing, foundations]
links: [DOC-056]
updated: 2026-11-30
---

# Setup plan (Vibe Coding Playbook, 2026-11-30)

Plans only. Nothing here has been executed.

## 1. Testing plan

**What exists:** backend pytest (SQLite in-memory, mocked broker, auth bypass in `backend/tests/conftest.py`), frontend Vitest with Testing Library and jsdom, a pre-commit hook (tsc, eslint, pytest, vitest), and GitHub Actions on push/PR to `main`. `backend/pytest.ini` defines an `e2e` marker, but no browser tests exist. **Playwright is not installed.**

**Install:** `@playwright/test` as a dev dependency in `frontend/`, Chromium only to start. Run against `npm run dev` with:
- a test-only auth bypass (Supabase Google OAuth cannot run in CI), mirroring the backend's existing bypass;
- a backend pointed at a disposable database and the mock broker, never the live Alpaca paper account or the Claude API;
- a CI job separate from the pre-commit hook (the hook is ~5s today; browser tests would make it much slower).

**First flows to cover, in order:**
1. **Portfolio list and kill switch:** open `/portfolios`, toggle a portfolio's `is_active` off, reload, confirm it stays off. This is the human safety control, so it comes first.
2. **Manual run cycle:** trigger "run" on one portfolio with the mock broker and a stubbed Claude response; confirm a row appears on `/trades` with the guardrail result.
3. **Friday report:** open `/reports` and confirm the report renders the portfolio's return against SPY after costs.
4. **Auth guard:** a signed-out visit to a protected page redirects to `/login`.
5. **Backtest:** configure and run a small backtest on `/backtest` against cached bars and confirm a result appears.

**Risk:** an end-to-end test that reaches the real broker or Claude would place paper orders or spend money. The bypass and mocks must be in place before the first test is written.

## 2. Module isolation plan

The backend already follows the target shape, and `tests/test_feature_isolation.py` enforces it. Current map:

| Area | Where it lives | State |
|---|---|---|
| Portfolios / trading pipeline | `backend/app/plans/` | Feature package; imports earnings and screener by design |
| Backtest | `backend/app/backtest/` | Self-contained (`strategies.py` is a deprecated shim) |
| Earnings | `backend/app/earnings/` | Self-contained |
| Forex | `backend/app/forex/` | Self-contained and deliberately siloed |
| Screener | `backend/app/screener/` | Self-contained |
| Reports | `backend/app/reports/` | Feature package |
| Shared | `analytics.py`, `bars.py`, `costs.py`, `risk.py`, `strategies/`, `pipeline_types.py` | App level, as intended |
| Not yet in a package | `claude_brain.py`, `market_data.py`, `technical_analysis.py`, `sector_rotation.py`, `position_sizing.py`, `guardrails.py`, `compliance.py`, `circuit_breaker.py`, `company.py`, `notifier.py`, `scheduler.py`, `routes/` | Mixed: some are shared infrastructure, some are single-feature code at the top level |

**Migration order (lowest risk first):**
1. Remove the `backtest/strategies.py` shim once nothing imports it (grep for the importer before deleting).
2. Move `company.py` (ticker hover card) into its own package; it has one route and no pipeline role.
3. Decide, file by file, whether the top-level modules are shared infrastructure (stay) or belong to one feature (move). Write each call in DOC-009.
4. Leave `claude_brain.py`, `guardrails.py`, `risk.py` and `scheduler.py` for last: they sit on the live trading path.

**What could break:** import paths used by the scheduler and executor at runtime (a missed import fails the 10:00 AM ET cycle, not a test), SQLAlchemy model registration in the root `models.py`, and test fixtures that patch modules by dotted path. Frontend route folders under `frontend/src/app/` stay where Next.js needs them; extract logic into `frontend/src/lib/` or components, never move route files.

## 3. Logging plan

**What exists:** 32 backend modules use Python `logging`; `app/error_tracker.py` keeps an in-memory ring buffer of the last 100 errors with `ERR-XXXXXX` reference codes (lost on restart); `app/logger.py` writes every trade decision to the `trades` table; `notifier.py` sends Slack alerts (for example, an UNPROTECTED stop). Railway captures stdout.

**Add:**
- One structured log line per trading cycle per portfolio: portfolio id, cycle type (normal / exit-only), decisions made, orders placed, guardrail blocks, duration. This is the record the Phase G gate review needs.
- Broker calls: order submit, fill, cancel, and every error, with the Alpaca order id.
- Claude calls: latency, token counts and cost per call (feeds `costs.py`), and timeouts.
- Persist error-tracker entries (a table or Railway log search) so errors survive a redeploy.
- Frontend: a client error boundary that reports to the backend's error endpoint with the page path.

**Never log:** API keys, JWTs, Supabase service keys, or full Claude prompts containing account balances in any place readable outside the backend.
