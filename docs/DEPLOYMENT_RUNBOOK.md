# VORTEX deployment runbook

## Phase 0 — research and safety
- No live account connection.
- No live order placement.
- Build and test the strategy locally/research-side before enabling the demo execution path.
- Store credentials outside the repository.

## Phase 1 — broker demo characterization
1. Open a demo account with the intended broker.
2. Record broker legal entity, account type, MT5 server name, server timezone, execution mode, commission, swap, and leverage.
3. Record symbol specifications and trading sessions for every candidate instrument.
4. Export broker-origin real ticks where available.
5. Measure spread and execution behavior across sessions, including rollover and news.

## Phase 2 — Azure host selection
1. Confirm Azure Free Account eligibility and exact offer dates.
2. Compare available free-eligible x64 Windows VM SKUs in the portal.
3. Start with B2ats v2 only if shown as eligible and available; benchmark CPU-credit behavior.
4. Test candidate regions against the exact broker server.
5. Audit all attached disk, IP, bandwidth, monitoring, and backup meters before proceeding.
6. Deploy with restricted RDP and budgets/alerts.

## Phase 3 — terminal deployment
1. Install MT5 from the broker's official distribution.
2. Sign in to the demo account only.
3. Install the compiled VORTEX EA.
4. Keep automated trading disabled while validating symbol discovery, quote freshness, logs, reconnects, and clock synchronization.
5. Run a no-trade soak test across multiple market sessions.
6. Reconcile all terminal and broker timestamps.

## Phase 4 — strategy validation
- Historical real-tick tests with variable costs.
- Train/validation/untouched test split.
- Walk-forward and parameter stability checks.
- Stress spread, slippage, latency, and order rejection.
- Demo forward test with broker execution reconciliation.
- Require documented positive net expectancy and acceptable drawdown across more than one market regime before any further review.

## Kill conditions
Immediately block new entries on:
- Terminal or network disconnection.
- Stale/missing quotes or clock drift.
- Spread or slippage beyond symbol/session limits.
- Daily loss or trade-count limit.
- Unexpected open position, partial-fill mismatch, or broker/terminal state divergence.
- Repeated order rejection or execution latency outside tested bounds.

A kill condition blocks new entries and alerts the operator. Position liquidation must follow a separately reviewed emergency policy; never assume that closing all positions at any price is always safer.
