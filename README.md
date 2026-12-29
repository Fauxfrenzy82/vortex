# VORTEX

A research-first MetaTrader 5 scalping system. The initial implementation is deliberately **demo-only** and contains no trading signal claiming an edge.

## Architecture
- `terminal/` — MQL5 Expert Advisor; tick-time checks and broker-side execution.
- `research/` — Python research package for cost-aware experiments and evaluation.
- `config/` — explicit risk and execution settings.
- `docs/` — validation, Azure VPS deployment, instrument/session research, and operational runbooks.

## Safety defaults
- Trading disabled by default (`EnableTrading=false`).
- Demo account required even after enabling the EA.
- No martingale, grid, averaging down, or unprotected positions.
- Prototype limits: 0.25% risk/trade, 1.5% daily equity drawdown, 2 positions, 30 trades/day, 4 consecutive losses. These are test ceilings, not optimized parameters.
- No strategy is considered valid until supported by out-of-sample evidence.
- Fixed spread points and fixed local session times are not treated as portable across brokers or daylight-saving changes.

## First run
1. Install MetaTrader 5 and open a **broker demo** account.
2. Copy `terminal/VortexEA.mq5` into `MQL5/Experts/Vortex/` and compile with MetaEditor.
3. Attach to a liquid symbol on a demo chart. Keep `EnableTrading=false` while validating feed, symbol properties, and logs.
4. Read `docs/VALIDATION.md` before enabling any demo execution.
5. With Python 3.11+: `python -m pip install -e '.[dev]'`, then `pytest` from `research/`.

## Hosting and market research
- `docs/AZURE_WINDOWS_VPS.md` — Azure Free Account limits, x64 VM candidate, cost traps, Windows/MT5 tuning, security, and latency benchmarking.
- `docs/INSTRUMENTS_AND_SESSIONS.md` — candidate FX/metals universe, dynamic symbol eligibility, session/DST policy, rollover and news controls.
- `docs/DEPLOYMENT_RUNBOOK.md` — broker demo characterization through VPS deployment and kill conditions.
- `docs/VALIDATION.md` — evidence gates before demo execution.

Azure free-tier eligibility, SKU coverage, regional availability, disk/IP/bandwidth charges, and offer terms must be verified in the user's own portal at deployment time. A VM's advertised location is not proof of low latency to a broker server.

Broker symbols, contract sizes, tick values, volume steps, stops levels, sessions, and suffixes must be discovered from the terminal. Gold specifications vary by broker.

## Current status
Foundation and deployment research documentation. No compiled EA, broker connection, backtest, forward test, or profitability evidence is represented by this repository yet.
