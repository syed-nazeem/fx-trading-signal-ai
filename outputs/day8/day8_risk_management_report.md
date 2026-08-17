# DAY 8 — RISK MANAGEMENT FRAMEWORK

## Executive Summary

A multi-pair FX risk framework was implemented for a $100,000
reference portfolio covering EUR/USD, USD/JPY, GBP/USD, AUD/USD,
and USD/INR.

The framework includes Parametric VaR, Historical Simulation VaR,
correlated Monte Carlo VaR, CVaR/Expected Shortfall, Kelly and
Half-Kelly sizing, stress testing, and portfolio exposure controls.

## Portfolio

Initial capital:
$100,000.00

Initial allocation:
20% to each of the five FX pairs.

The historical correlation matrix demonstrated material cross-pair
dependence, supporting correlated Monte Carlo simulation.

## VaR Comparison

95% Parametric VaR:
$77.83

99% Parametric VaR:
$110.33

95% Historical VaR:
$69.92

99% Historical VaR:
$134.27

95% Monte Carlo VaR:
$77.38

99% Monte Carlo VaR:
$110.39

## Expected Shortfall

95% Historical CVaR:
$113.10

99% Historical CVaR:
$200.00

CVaR is larger than VaR because it measures the average loss within
the extreme tail beyond the VaR threshold.

## Kelly Sizing

Win probability:
50.9650%

Payoff ratio:
0.9991

Full Kelly:
1.8871%

Half-Kelly:
0.9435%

Full Kelly position:
$1,887.08

Half-Kelly position:
$943.54

The Kelly estimates are empirical hourly-return approximations and
not trade-level estimates.

## Stress Testing

Worst observed historical portfolio return:
-0.6869%

Worst observed historical loss:
$686.93

Stress scenarios:

-1%  -> -$1,000
-2%  -> -$2,000
-5%  -> -$5,000
-10% -> -$10,000

All stress scenarios exceeded the worst single historical portfolio
loss in the sample.

## Risk Limits

Maximum single-pair exposure:
15%

Maximum portfolio drawdown:
10%

The original equal-weight portfolio violated the 15% single-pair
exposure limit because each pair had a 20% allocation.

## Risk-Capped Portfolio

EUR/USD:
15%

USD/JPY:
15%

GBP/USD:
15%

AUD/USD:
15%

USD/INR:
15%

Cash / reserve:
25%

Risk-capped 95% Historical VaR:
$52.44

Risk-capped 99% Historical VaR:
$100.70

Risk-capped 95% Historical CVaR:
$84.82

Risk-capped 99% Historical CVaR:
$150.00

The capped portfolio reduced modeled volatility and tail risk while
retaining diversified FX exposure and maintaining a 25% cash reserve.

## Final Risk Framework

Risk estimation
    ->
VaR comparison
    ->
CVaR / tail-loss analysis
    ->
Monte Carlo simulation
    ->
Stress testing
    ->
Kelly / Half-Kelly sizing
    ->
Exposure limits
    ->
Portfolio monitoring

## Conclusion

No single risk metric is sufficient.

VaR provides a loss threshold, CVaR measures severity inside the tail,
Monte Carlo incorporates cross-pair dependence, stress tests expose
severe deterministic scenarios, and Kelly provides a sizing estimate.

These measures should be combined with explicit exposure and drawdown
limits.

The results are research/backtesting estimates and are not guarantees
of live-trading performance.