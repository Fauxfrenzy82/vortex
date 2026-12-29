# Instrument and session research policy

VORTEX must choose instruments from measured tradability, not a hard-coded claim that a particular market is always best.

## Candidate universe

| Instrument | Research hypothesis | Principal risks |
|---|---|---|
| EURUSD | Deep liquidity and often competitive transaction costs; candidate for spread-sensitive scalping | News shocks, spread widening, broker-specific execution |
| USDJPY | Potentially clean intraday momentum regimes | Sudden policy/intervention moves and event risk |
| GBPUSD | Larger intraday movement may create opportunity | Wider spread, abrupt volatility and slippage |
| XAUUSD | High intraday range and momentum episodes | Large spread/slippage variance, contract differences, fast gaps |
| USDCHF / AUDUSD | Candidate range/mean-reversion regimes | Regime shifts, lower opportunity frequency at some hours |

These are hypotheses to test, not performance guarantees or a ranking. The system must be able to reject all instruments when expected net edge is below costs.

## Instrument eligibility

For every broker symbol, discover at runtime:
- Exact symbol name and suffix.
- Digits, point, tick size, tick value, contract size.
- Minimum/maximum volume and volume step.
- Stops/freeze levels, execution mode, filling modes.
- Trading sessions, swap/commission model, margin requirements.
- Live bid/ask, spread distribution, quote frequency, and observed slippage.

Never assume XAUUSD contract specifications or pip/point conventions are the same across brokers.

A spread limit expressed as a fixed number of points is not portable. Evaluate spread in price/ticks and monetary cost per planned volume, then compare it with expected target, stop distance, and expected gross edge. Require a symbol/session-specific cost budget.

## Session policy

The London–New York overlap is a candidate high-liquidity window, not a guaranteed profitable window. The often-used 12:00–16:00 UTC / 15:00–19:00 East Africa Time window is an approximate planning interval only. UK and US daylight-saving changes occur on different dates, so the overlap shifts seasonally.

VORTEX should:
- Store all event and market timestamps in UTC.
- Convert to broker time and East Africa Time only for display.
- Use a DST-aware session calendar rather than fixed local clock hours.
- Learn each symbol's spread, volatility, quote rate, and slippage by session.
- Block the broker's actual rollover window based on observed server time and spread behavior, not an assumed 00:00 EAT.
- Avoid scheduled high-impact releases according to a maintained economic calendar, with configurable pre/post event buffers.
- Revalidate sessions around holidays, daylight-saving transitions, and broker schedule changes.

## Strategy-to-instrument selection

Evaluate at least:
1. Micro-momentum / short-horizon breakout.
2. Short-horizon mean reversion, only when regime and spread support it.
3. Volatility-regime-conditioned entries.
4. Session-conditioned variants, including XAUUSD as a separate risk profile.

For each strategy-symbol-session combination, report net expectancy after spread, commission, swap, slippage, and rejected/partial execution effects. Use out-of-sample and walk-forward tests. Do not select a market because it has the largest candle range; high volatility can increase adverse selection and execution cost.
