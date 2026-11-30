---
id: DOC-056
type: decision-log
status: active
phase: null
owner: james
tags: [foundations]
links: [DOC-009, ADR-001]
updated: 2026-11-30
---

# Decisions (index)

This repo already keeps two decision records. This file points to them so the
Vibe Coding Playbook's "read /docs/decisions.md first" rule lands in the right place.

- **Small calls:** [`engineering/decision-log.md`](engineering/decision-log.md) (DOC-009). One line each: date, decision, why.
- **Big, costly-to-reverse calls:** [`engineering/adrs/`](engineering/adrs/) (ADR-###).
- **Trading rules:** [`product/trading-charter.md`](product/trading-charter.md) (DOC-054) is the rulebook, not a decision log.

Add new decisions to DOC-009 or a new ADR, not here, so there is one log rather than two.

## Entries recorded here

| Date | Decision | Why |
|---|---|---|
| 2026-07-22 | Portfolio-only execution model: every trade runs through a Portfolio, no global trader ([ADR-001](engineering/adrs/ADR-001-portfolio-only-execution-model.md)) | Restated here as the one existing architecture choice the playbook asks this file to name |
| 2026-11-30 | Vibe Coding Playbook added to CLAUDE.md. Its "features in /features/<name>, shared code in /shared" rule was adapted to the existing layout: backend feature packages under `backend/app/<feature>/`, shared code at the `backend/app/` level and `frontend/src/lib/`, Next.js route folders left where the router needs them | The repo already enforces feature isolation (`tests/test_feature_isolation.py`); a second folder convention would conflict with it |
| 2026-11-30 | `docs/decisions.md` is an index to DOC-009 and the ADRs, not a third log | Two logs drift apart, and the docs board already reads DOC-009 |
