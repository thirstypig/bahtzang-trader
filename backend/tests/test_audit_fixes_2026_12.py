"""Regression tests for three 2026-08-16 audit findings fixed 2026-12-10.

P1-2  Daily snapshots were valued at the PREVIOUS day's close: the bar request
      ended at date.today() (midnight, which excludes today's bar) and the 4:05 PM
      snapshot reused the morning indicator cache. The equity curve, the Friday
      SPY comparison and the Phase G gate all read those snapshots.
P1-3  The 7 AM earnings refresh only covered held symbols, so a new buy from the
      screener never had an earnings date and the pre-earnings size cut never fired.
P2-9  Only APITimeoutError was caught around the Claude call; a 429/529/connection
      error killed the cycle with no hold logged (the RISK-003 outage signature).
"""

from datetime import date, datetime, timedelta, timezone
from unittest.mock import AsyncMock, MagicMock, patch

import anthropic
import httpx
import pandas as pd
import pytest

from app import claude_brain, technical_analysis as ta


# ── P1-2: snapshot prices are today's close, not yesterday's ────────────────

def _bars(ticker: str, closes: list[float]) -> pd.DataFrame:
    """A multi-index (symbol, timestamp) bars frame shaped like alpaca-py's .df."""
    n = len(closes)
    idx = pd.MultiIndex.from_product(
        [[ticker], pd.date_range(end="2026-12-10", periods=n, freq="B", tz="UTC")],
        names=["symbol", "timestamp"],
    )
    return pd.DataFrame(
        {"open": closes, "high": closes, "low": closes, "close": closes,
         "volume": [1_000_000] * n},
        index=idx,
    )


@pytest.fixture(autouse=True)
def _reset_indicator_cache():
    """Fresh cache per test; pandas_ta is stubbed in conftest, so stand in for the math.

    These tests are about caching and the bar window, not indicator values.
    """
    ta._indicator_cache.clear()
    ta._cache_date = None
    with patch.object(ta, "_compute_indicators",
                      side_effect=lambda df: {"price": round(float(df["close"].iloc[-1]), 2)}):
        yield
    ta._indicator_cache.clear()
    ta._cache_date = None


@pytest.mark.asyncio
async def test_include_today_requests_bars_through_now_not_midnight():
    fetch = AsyncMock(return_value=_bars("SPY", [100.0] * 250))
    with patch.object(ta, "_fetch_daily_bars", fetch):
        await ta.get_indicators(["SPY"], include_today=True)

    end = fetch.call_args.kwargs["end"]
    assert isinstance(end, datetime), "a bare date means midnight and drops today's bar"
    assert end.date() >= datetime.now(timezone.utc).date() - timedelta(days=1)


@pytest.mark.asyncio
async def test_include_today_bypasses_the_morning_cache():
    ta._cache_date = date.today()
    ta._indicator_cache["SPY"] = {"price": 724.75}  # morning value, yesterday's close
    fetch = AsyncMock(return_value=_bars("SPY", [100.0] * 249 + [703.50]))
    with patch.object(ta, "_fetch_daily_bars", fetch):
        result = await ta.get_indicators(["SPY"], include_today=True)

    assert result["SPY"]["price"] == 703.50
    # and it must not overwrite the trading cycle's completed-bar cache
    assert ta._indicator_cache["SPY"]["price"] == 724.75


@pytest.mark.asyncio
async def test_include_today_retries_with_delayed_end_when_recent_data_refused():
    calls = []

    async def fetch(tickers, lookback_days=365, end=None):
        calls.append(end)
        if len(calls) == 1:
            raise RuntimeError("subscription does not permit querying recent SIP data")
        return _bars("SPY", [100.0] * 250)

    with patch.object(ta, "_fetch_daily_bars", side_effect=fetch):
        result = await ta.get_indicators(["SPY"], include_today=True)

    assert "SPY" in result
    assert len(calls) == 2
    assert calls[1] <= calls[0] - timedelta(minutes=15)


@pytest.mark.asyncio
async def test_trading_cycle_still_uses_completed_bars():
    """The decision inputs must not change mid-experiment: default stays date.today()."""
    fetch = AsyncMock(return_value=_bars("SPY", [100.0] * 250))
    with patch.object(ta, "_fetch_daily_bars", fetch):
        await ta.get_indicators(["SPY"])
    assert fetch.call_args.kwargs.get("end") is None  # None → _fetch_daily_bars uses date.today()


@pytest.mark.asyncio
async def test_new_day_drops_old_cached_prices_when_fetch_fails():
    ta._cache_date = date.today() - timedelta(days=3)
    ta._indicator_cache["AAPL"] = {"price": 150.0}
    # The batch succeeds but AAPL is missing from it (one ticker dropped).
    fetch = AsyncMock(return_value=_bars("MSFT", [400.0] * 250))
    with patch.object(ta, "_fetch_daily_bars", fetch):
        first = await ta.get_indicators(["AAPL", "MSFT"])
        second = await ta.get_indicators(["AAPL", "MSFT"])
    assert "AAPL" not in first
    assert "AAPL" not in second, "a 3-day-old price must not come back as today's"


@pytest.mark.asyncio
async def test_snapshots_ask_for_todays_bar(db_session):
    from app.plans.snapshots import take_plan_snapshots
    from tests.conftest import make_plan, make_trade

    plan = make_plan(db_session, budget=10000, virtual_cash=5000)
    make_trade(db_session, plan.id, ticker="AAPL", action="buy", quantity=10, price=150)
    get_ind = AsyncMock(return_value={"AAPL": {"price": 160.0}})
    with patch("app.plans.snapshots.get_indicators", new=get_ind):
        await take_plan_snapshots(db_session)
    assert get_ind.call_args.kwargs.get("include_today") is True


# ── P1-3: earnings refresh covers the screener universe ────────────────────

@pytest.mark.asyncio
async def test_earnings_refresh_covers_screener_universe_not_just_holdings(db_session):
    from app import scheduler
    from app.screener.universe import SCREENER_UNIVERSE

    broker = MagicMock()
    broker.get_positions = AsyncMock(return_value=[
        {"instrument": {"symbol": "ZZZZ"}},      # held, not in the universe
        {"instrument": {"symbol": "BTC/USD"}},   # crypto — never sent to Finnhub
    ])
    refresh = AsyncMock(return_value=0)
    with patch("app.scheduler.SessionLocal", return_value=db_session), \
         patch("app.brokers.alpaca.AlpacaBroker", return_value=broker), \
         patch("app.earnings.client.refresh_earnings", refresh):
        await scheduler._refresh_earnings()

    symbols = set(refresh.call_args.args[1])
    assert "ZZZZ" in symbols
    assert set(SCREENER_UNIVERSE) <= symbols
    assert "BTC/USD" not in symbols


@pytest.mark.asyncio
async def test_earnings_refresh_runs_with_no_positions(db_session):
    from app import scheduler

    broker = MagicMock()
    broker.get_positions = AsyncMock(return_value=[])
    refresh = AsyncMock(return_value=0)
    with patch("app.scheduler.SessionLocal", return_value=db_session), \
         patch("app.brokers.alpaca.AlpacaBroker", return_value=broker), \
         patch("app.earnings.client.refresh_earnings", refresh):
        await scheduler._refresh_earnings()
    refresh.assert_awaited_once()


# ── P2-9: any Claude API error → logged hold, not a crashed cycle ──────────

_REQ = httpx.Request("POST", "https://api.anthropic.com/v1/messages")

_API_ERRORS = [
    anthropic.RateLimitError("rate limited", response=httpx.Response(429, request=_REQ), body=None),
    anthropic.InternalServerError("overloaded", response=httpx.Response(529, request=_REQ), body=None),
    anthropic.APIConnectionError(request=_REQ),
    anthropic.APITimeoutError(request=_REQ),
]


@pytest.mark.asyncio
@pytest.mark.parametrize("exc", _API_ERRORS, ids=lambda e: type(e).__name__)
async def test_trade_decision_holds_on_any_api_error(exc):
    with patch.object(claude_brain.client.messages, "create", new=AsyncMock(side_effect=exc)):
        decisions = await claude_brain.get_trade_decision(
            positions=[], cash_available=10_000, market_data=[], news=[],
            guardrails_config={"risk_profile": "moderate", "trading_goal": "maximize_returns"},
        )
    assert len(decisions) == 1
    assert decisions[0]["action"] == "hold"
    assert type(exc).__name__ in decisions[0]["reasoning"] or "timed out" in decisions[0]["reasoning"]


@pytest.mark.asyncio
@pytest.mark.parametrize("exc", _API_ERRORS, ids=lambda e: type(e).__name__)
async def test_review_fails_closed_on_any_api_error(exc):
    plan = MagicMock(strategy_id="sma_crossover", trading_goal="maximize_returns",
                     risk_profile="moderate")
    decision = {"action": "buy", "ticker": "AAPL", "quantity": 5, "confidence": 0.7,
                "reasoning": "x"}
    context = {"cash_available": 1000.0, "positions": [], "quotes": [], "news": [],
               "technicals_csv": "", "earnings_csv": "", "sector_csv": "",
               "trading_goal": "maximize_returns", "risk_profile": "moderate"}
    with patch.object(claude_brain.client.messages, "create", new=AsyncMock(side_effect=exc)):
        review = await claude_brain.review_trade_decision(decision, context, plan)
    assert review["confirmed"] is True
    assert review["override_decision"] is None
