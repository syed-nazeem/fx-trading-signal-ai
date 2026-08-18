# DAY 9 — R IMPLEMENTATION REPORT

## 1. Objective

Day 9 implemented the required R components of the FX Trading Signal AI project: signal generation and statistics, machine-learning models, Monte Carlo simulation, ggplot2 visualizations, and an R Shiny dashboard prototype.

## 2. R Environment

- R version: 4.6.1
- tidyverse
- caret
- xgboost
- shiny
- ggplot2

## 3. R Signal Generation

The existing Day 3 signal dataset was loaded into R using tidyverse. The dataset contains 59,492 observations across five FX pairs.

Pairs:

- AUD/USD
- EUR/USD
- GBP/USD
- USD/INR
- USD/JPY

The R workflow reproduced signal distributions and signal-direction statistics and generated publication-quality visualizations.

## 4. Visualizations

The following figures were produced:

- `day9_r_signal_distribution.png`
- `day9_r_eurusd_price_signals.png`
- `day9_r_monte_carlo_distribution.png`

The Shiny dashboard also displays BUY/STRONG_BUY and SELL/STRONG_SELL markers on the selected pair's price chart.

## 5. Random Forest

A leakage-free next-bar direction target was created from the next hour's price movement. The chronological split used 80% of the data for training and 20% for testing.

Random Forest accuracy: 46.26%

Majority baseline accuracy: 46.40%

The Random Forest result is approximately equal to the majority baseline and therefore does not demonstrate meaningful predictive improvement in this experiment.

## 6. XGBoost

XGBoost was implemented using the native R xgboost interface because the installed xgboost version was incompatible with caret's xgbTree wrapper.

XGBoost accuracy: 35.59%

XGBoost performed below the majority-class baseline in this experiment.

## 7. Model Comparison

| Model | Accuracy | Kappa |
|---|---:|---:|
| Random Forest | 46.26% | 0.0055 |
| XGBoost | 35.59% | -0.0068 |
| Majority Baseline | 46.40% | — |

## 8. Monte Carlo Simulation

A 100,000-simulation correlated five-pair Monte Carlo experiment was performed using the historical return mean vector and covariance matrix.

95% Monte Carlo VaR: $86.90

99% Monte Carlo VaR: $123.95

95% Monte Carlo CVaR: $109.75

99% Monte Carlo CVaR: $142.60

## 9. Shiny Dashboard

The R Shiny prototype provides:

- Currency-pair selection
- Adjustable recent-observation window
- Interactive price chart
- BUY and SELL signal markers
- Monte Carlo VaR/CVaR table
- R model comparison table
- Latest signal information

## 10. Final Conclusion

Day 9 successfully implemented the requested R workflow. The signal-generation and visualization components reproduce the available project data, the Monte Carlo engine produces reproducible risk estimates, and the Shiny dashboard provides an interactive prototype.

The leakage-free next-bar prediction experiment did not demonstrate predictive improvement over the majority baseline. This result should be interpreted as an empirical finding for the current feature set, target definition, and historical sample rather than as a general statement that machine learning cannot be useful for FX prediction.

## 11. Limitations

- The ML experiment uses a specific next-bar classification target.
- The model comparison uses one chronological holdout period.
- Monte Carlo results depend on the historical distribution and covariance assumptions.
- The Shiny application is a prototype, not a production real-time trading system.

