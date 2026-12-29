from vortex_research.metrics import Trade, evaluate

def test_costs_are_deducted_before_metrics():
    result = evaluate([Trade(2.0, commission=0.5, slippage=0.5), Trade(-1.0)])
    assert result.net_profit == 0.0
    assert result.expectancy == 0.0
    assert result.trades == 2

def test_drawdown_uses_equity_peak():
    result = evaluate([Trade(100), Trade(-50)], starting_equity=1000)
    assert round(result.max_drawdown_pct, 4) == round(50/1100*100, 4)

def test_empty_sample_is_defined():
    assert evaluate([]).trades == 0
