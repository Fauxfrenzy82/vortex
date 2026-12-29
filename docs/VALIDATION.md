# Validation gates

A strategy must pass every gate before demo execution is enabled. A backtest is not proof of future profitability.

1. **Data integrity:** broker-origin tick data; timestamps and gaps audited; symbol sessions and contract specifications recorded.
2. **Cost model:** variable spread, commission, swap, slippage, requotes/rejections, and execution delay included. Stress costs above median.
3. **Research hygiene:** define hypothesis and parameters before testing; separate training, validation, and untouched test periods; do not repeatedly tune against the final holdout.
4. **Robustness:** walk-forward evaluation, parameter perturbation, session/regime splits, and sensitivity to spread/slippage. Report trade count and uncertainty, not just return.
5. **Demo forward test:** use the target broker; reconcile requested vs filled prices, latency, partial fills, rejected orders, and realized costs across multiple regimes.
6. **Operational controls:** verify disconnect handling, stale ticks, abnormal spreads, daily loss lockout, restart behavior, and manual kill switch.

Minimum evidence report: data source and period; symbol specification snapshot; gross/net P&L; expectancy; profit factor; max drawdown; trade count; win rate; cost breakdown; exposure; session/regime results; walk-forward results; and limitations.

Do not promote to live trading solely because a demo period is profitable. A separate explicit review is required.
