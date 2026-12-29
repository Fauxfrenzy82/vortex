from dataclasses import dataclass
from math import sqrt
from typing import Iterable

@dataclass(frozen=True)
class Trade:
    gross_pnl: float
    commission: float = 0.0
    swap: float = 0.0
    slippage: float = 0.0

    @property
    def net_pnl(self) -> float:
        return self.gross_pnl - self.commission - self.swap - self.slippage

@dataclass(frozen=True)
class Performance:
    trades: int
    net_profit: float
    expectancy: float
    profit_factor: float
    max_drawdown_pct: float
    win_rate: float
    sharpe_per_trade: float

def evaluate(trades: Iterable[Trade], starting_equity: float = 10_000.0) -> Performance:
    rows = list(trades)
    if starting_equity <= 0:
        raise ValueError("starting_equity must be positive")
    if not rows:
        return Performance(0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0)
    pnls = [t.net_pnl for t in rows]
    gains = sum(x for x in pnls if x > 0)
    losses = -sum(x for x in pnls if x < 0)
    equity = peak = starting_equity
    max_dd = 0.0
    for pnl in pnls:
        equity += pnl
        peak = max(peak, equity)
        if peak > 0:
            max_dd = max(max_dd, (peak-equity)/peak*100)
    mean = sum(pnls)/len(pnls)
    variance = sum((x-mean)**2 for x in pnls)/len(pnls)
    std = sqrt(variance)
    sharpe = mean/std*sqrt(len(pnls)) if std else 0.0
    pf = gains/losses if losses else (float("inf") if gains else 0.0)
    return Performance(len(rows), sum(pnls), mean, pf, max_dd, sum(x > 0 for x in pnls)/len(pnls), sharpe)
