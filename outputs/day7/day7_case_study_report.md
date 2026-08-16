# DAY 7 — FX CASE STUDY RESEARCH & ANALYSIS

## Executive Summary

This Day 7 analysis examines four official FX case studies specified
in the project guide:

1. USD/JPY Carry Trade Unwind — July-August 2024
2. GBP Flash Crash — October 2016
3. USD/INR Range Trade / RBI Intervention — 2023-2024
4. EUR/CHF Floor Removal — January 2015

The objective is to quantify market and portfolio impact, assess the
behavior and limitations of signal systems, and propose signal or
risk-management adaptations appropriate to each market regime.

Two cases, C1 and C3, were analyzed quantitatively using the available
project dataset. C2 and C4 predate the available dataset or involve a
currency pair not present in it, so their event calculations use the
figures specified in the project guide.

The central finding is that a single fixed signal architecture is not
appropriate for every FX regime. The case studies support a
regime-aware framework that can switch between trend-following,
mean-reversion, volatility/liquidity protection, and independent
portfolio risk controls.

---

# 1. Methodology

## 1.1 Model portfolio

The quantitative analyses use a reference portfolio capital of:

**$100,000**

Where the underlying pair quotation permits a direct USD P&L
calculation, a $100,000 notional position is used.

For C4, the project guide provides an EUR/CHF price shock but does not
provide a historical CHF/USD conversion rate. Therefore, the C4
calculation reports the direct CHF-equivalent price impact and applies
the project's 15% portfolio exposure limit without inventing a
historical conversion rate.

## 1.2 Data limitations

The project dataset spans approximately:

**2024-08-13 to 2026-08-13**

and contains:

- EUR/USD
- USD/JPY
- GBP/USD
- AUD/USD
- USD/INR

Therefore:

- C1 is only partially represented.
- C2 is outside the dataset period.
- C3 is only partially represented.
- C4 is not represented because EUR/CHF is absent from the dataset.

These limitations are explicitly preserved throughout the analysis.

---

# 2. Case Study 1 — USD/JPY Carry Trade Unwind

## 2.1 Event background

The project guide describes the July-August 2024 USD/JPY carry-trade
unwind as a major regime-change event. The guide notes that USD/JPY
fell from approximately 162 toward 142 and that crowded carry
positions suffered significant losses.

The guide also states that conventional moving-average systems could
remain long while momentum and volatility conditions were already
deteriorating.

## 2.2 Available quantitative window

Because the dataset begins on 2024-08-13, the complete July-to-August
event cannot be reconstructed.

The available event window used here is:

**2024-08-13 08:00 UTC to 2024-08-30 20:00 UTC**

Observations:

**322**

Starting close:

**147.841003**

Ending close:

**146.166000**

Available-window market return:

**-1.13%**

Minimum close:

**143.707993**

Maximum close:

**149.292999**

## 2.3 Model-position impact

A $100,000 long USD/JPY position produced:

**$-1,145.96**

A $100,000 short USD/JPY position produced:

**$1,145.96**

The available event window was therefore unfavorable to a simple
long position.

## 2.4 Signal-system behavior

The signal engine generated a mixture of BUY, SELL, STRONG_BUY,
STRONG_SELL and HOLD states.

The first STRONG_SELL occurred at:

**2024-08-16 17:00:00+00:00**

The first LONG-to-SHORT reversal occurred at:

**2024-08-23 05:00:00+00:00**

The worst one-hour return occurred at:

**2024-08-23 14:00:00+00:00**

with a return of:

**-0.71%**

## 2.5 Reaction-delay analysis

STRONG_SELL to LONG-to-SHORT reversal:

**156.0 hours**

STRONG_SELL to worst hourly move:

**165.0 hours**

LONG-to-SHORT reversal to worst hourly move:

**9.0 hours**

This indicates that the indicator layer detected bearish conditions
before the worst hourly move, but the actual position transition
occurred substantially later.

## 2.6 Signal-path P&L

Using the observed SignalDirection path:

Net signal-path P&L:

**$-30.75**

Signal-path return:

**-0.03%**

Maximum drawdown:

**$-3,030.68**

The dynamic signal path therefore materially reduced the simple
long-only directional loss over the available window, although it did
not produce a positive net return.

## 2.7 Recommended adaptation

The C1 adaptation should include:

- explicit regime-change detection,
- momentum deterioration confirmation,
- volatility escalation monitoring,
- faster exposure reduction,
- faster long-to-short transition,
- carry-position concentration monitoring.

The objective is not merely to detect a bearish signal, but to ensure
that detection translates into timely position changes.

---

# 3. Case Study 2 — GBP Flash Crash

## 3.1 Event background

The project guide describes the 7 October 2016 GBP/USD flash crash.

The stated price move was approximately:

**1.2600 → 1.1841**

over approximately two minutes during Asian-session trading.

The guide attributes the episode to algorithmic trading amplification
under thin liquidity conditions.

## 3.2 Quantitative impact

Market return:

**-6.02%**

A $100,000 long GBP/USD position produced:

**$-7,590.00**

A $100,000 short position produced:

**$7,590.00**

This demonstrates how quickly a large directional loss can occur
during a liquidity shock.

## 3.3 Signal-system weakness

The key issue is not simply that trend-following systems were
incorrect.

The project guide explains that trend signals had captured the
broader post-Brexit downtrend but were not prepared for the extreme
velocity of the crash.

Stop-loss orders could also be executed far from intended levels due
to gaps.

## 3.4 Recommended adaptation

The signal system should incorporate:

- session-aware position sizing,
- liquidity scoring,
- gap detection,
- execution-quality checks,
- order-type discipline,
- temporary trading suspension during extreme illiquidity.

A signal that looks correct under normal liquidity can still produce
poor realized P&L if execution conditions deteriorate sharply.

---

# 4. Case Study 3 — USD/INR Range Trade and RBI Intervention

## 4.1 Event background

The project guide describes USD/INR during 2023-2024 as a heavily
managed range environment associated with RBI intervention.

The guide describes an approximate 82.50-83.50 range and explains that
standard trend-following signals can generate false breakouts in this
type of regime.

## 4.2 Available dataset window

The available quantitative window is:

**2024-08-13 to 2024-12-31**

Observations:

**2,043**

Starting close:

**83.9450 approximately**

Ending close:

**85.5330 approximately**

Minimum close:

**83.4430 approximately**

Maximum close:

**85.7325 approximately**

The available sample therefore does not reproduce the full
82.50-83.50 range described for the broader historical period.

## 4.3 Regime classification

The implemented RangeRatio regime detector classified:

RANGE_BOUND:

**2,021 observations**

TRANSITIONING:

**20 observations**

TRENDING:

**0 observations**

The mean RangeRatio was approximately:

**0.196**

The maximum observed RangeRatio was approximately:

**0.605**

This strongly suggests that, under this specific regime-detection
definition, the available sample behaves predominantly as a
range-bound environment.

## 4.4 Mean-reversion test

A simple mean-reversion strategy generated:

Net P&L:

**$5,162.73**

Return:

**5.16%**

Maximum drawdown:

**$-556.26**

## 4.5 Trend-following comparison

A simple SMA(10,50) trend-following strategy generated:

Net P&L:

**$-918.68**

Return:

**-0.92%**

Maximum drawdown:

**$-1,876.46**

The mean-reversion approach therefore materially outperformed the
simple trend-following approach within this available sample.

## 4.6 Regime-adaptive approach

The regime-adaptive strategy selected mean reversion during
RANGE_BOUND conditions and remained cautious during TRANSITIONING
conditions.

Adaptive P&L:

**$5,077.11**

Adaptive return:

**5.08%**

Adaptive maximum drawdown:

**$-556.26**

The result was close to the pure mean-reversion result, with a small
difference caused by the cautious treatment of transitional
observations.

## 4.7 Recommended adaptation

The C3 system should dynamically select the signal family:

- TRENDING → trend-following,
- RANGE_BOUND → mean-reversion,
- TRANSITIONING → reduced exposure or HOLD.

This is more appropriate than applying a single trend-following
strategy to every currency pair.

---

# 5. Case Study 4 — EUR/CHF Floor Removal

## 5.1 Event background

The project guide describes the 15 January 2015 SNB decision to remove
the EUR/CHF floor at 1.2000.

The guide states that EUR/CHF fell from approximately:

**1.2000 → 0.8500**

within minutes.

This was an extreme central-bank policy shock.

## 5.2 Quantitative impact

Market return:

**-29.17%**

A $100,000-equivalent long position has a direct price impact of:

**-35,000.00 CHF-equivalent**

Because the required historical CHF/USD conversion rate is not part of
the provided dataset, this report does not invent a USD conversion.

## 5.3 Independent risk-control test

The project guide recommends a maximum single-pair exposure of 15%.

For the $100,000 model portfolio:

Maximum EUR/CHF exposure:

**$15,000.00**

Approximate shock loss at that exposure:

**$-4,375.00**

Remaining portfolio capital after that simplified shock:

**$95,625.00**

## 5.4 Main lesson

This case demonstrates a fundamental principle:

A trading signal cannot reliably predict every central-bank black-swan
event.

Therefore, risk controls must operate independently of signal quality.

Required protections include:

- maximum pair exposure,
- diversification,
- emergency loss limits,
- suspension logic,
- black-swan protection rules.

---

# 6. Cross-Case Comparison

## C1 — Regime Shift

Weakness:

Delayed position adaptation.

Adaptation:

Faster regime detection and position transition.

## C2 — Liquidity Shock

Weakness:

Normal signals do not account for extreme execution conditions.

Adaptation:

Liquidity and session-aware risk management.

## C3 — Range Regime

Weakness:

Trend-following generates false breakouts.

Adaptation:

Automatic regime detection and mean-reversion switching.

## C4 — Black Swan

Weakness:

Signal systems cannot reliably predict central-bank shocks.

Adaptation:

Independent portfolio exposure and loss controls.

---

# 7. Unified Regime-Aware Architecture

The four case studies support a multi-layer signal architecture.

## Layer 1 — Regime Detection

Determine whether the market is:

- trending,
- range-bound,
- transitioning,
- crisis/abnormally volatile.

## Layer 2 — Signal Selection

Use:

- trend-following during confirmed trends,
- mean-reversion during stable ranges,
- reduced activity during transition,
- defensive or flat positioning during crisis conditions.

## Layer 3 — Volatility and Liquidity Filters

Monitor:

- ATR,
- volatility expansion,
- session liquidity,
- abnormal price gaps,
- execution conditions.

## Layer 4 — Position Sizing

Position size should decrease as market uncertainty increases.

## Layer 5 — Independent Risk Controls

Signal confidence should never override:

- maximum single-pair exposure,
- maximum portfolio drawdown,
- emergency stop rules,
- black-swan protection.

---

# 8. Overall Findings

The four case studies collectively show that signal effectiveness
depends strongly on market regime.

C1 demonstrates that a signal can detect deterioration without
translating that information into timely position changes.

C2 demonstrates that even a directionally correct signal can fail at
the execution layer during an extreme liquidity shock.

C3 demonstrates that a signal family appropriate for a trending market
can be inferior when the market is range-bound.

C4 demonstrates that some events are fundamentally unpredictable by
signal logic and therefore require independent portfolio-level risk
controls.

The strongest design implication is therefore a regime-aware FX signal
architecture rather than a single permanent signal rule.

---

# 9. Limitations

C1 and C3 use only portions of the broader historical periods
described in the project guide because the available dataset begins in
August 2024.

C2 uses project-guide event figures because October 2016 is outside
the available dataset.

C4 uses project-guide event figures because EUR/CHF is not included
in the dataset and the event predates the available data.

The quantitative strategy experiments are research backtests and do
not constitute evidence of guaranteed live-trading profitability.

---

# 10. Final Conclusion

The Day 7 case studies demonstrate that an effective FX signal
system should not be static.

The architecture should recognize regime changes, adapt the signal
family to market structure, incorporate volatility and liquidity
information, respond rapidly to deterioration, and maintain
independent portfolio-level risk controls.

The resulting framework is:

REGIME DETECTION
        ↓
SIGNAL SELECTION
        ↓
VOLATILITY / LIQUIDITY FILTER
        ↓
POSITION SIZING
        ↓
EXECUTION CONTROLS
        ↓
INDEPENDENT RISK LIMITS

This architecture directly addresses the four failure modes revealed
by the case studies: regime shifts, liquidity shocks, range-bound
markets, and unpredictable central-bank black-swan events.