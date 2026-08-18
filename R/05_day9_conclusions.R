# ============================================================
# DAY 9 - STEP 18
# FINAL R CONCLUSIONS
# ============================================================

library(tidyverse)

output_dir <- "outputs/day9"

# ------------------------------------------------------------
# Load consolidated results
# ------------------------------------------------------------

summary_data <- read_csv(
  file.path(
    output_dir,
    "day9_r_consolidated_results.csv"
  ),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Extract metrics
# ------------------------------------------------------------

rf_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "Accuracy" &
    summary_data$Section == "Random Forest"
  ]
)

xgb_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "Accuracy" &
    summary_data$Section == "XGBoost"
  ]
)

baseline_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "Accuracy" &
    summary_data$Section == "Majority Baseline"
  ]
)

mc_var_95 <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "95% VaR USD"
  ]
)

mc_var_99 <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "99% VaR USD"
  ]
)

mc_cvar_95 <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "95% CVaR USD"
  ]
)

mc_cvar_99 <- as.numeric(
  summary_data$Value[
    summary_data$Metric == "99% CVaR USD"
  ]
)

# ------------------------------------------------------------
# Create conclusions
# ------------------------------------------------------------

day9_conclusions <- paste0(

"DAY 9 - R IMPLEMENTATION
",
"========================

",

"PROJECT OBJECTIVE
",
"-----------------
",
"Day 9 implemented the required R components of the FX Trading
Signal AI project, including signal analysis, machine learning,
Monte Carlo simulation, ggplot2 visualization, and an R Shiny
dashboard prototype.

",

"R SIGNAL GENERATION
",
"-------------------
",
"The existing Day 3 signal dataset was loaded into R using tidyverse.

",
"Dataset rows: 59,492
",
"Currency pairs: 5
",
"Pairs: AUD/USD, EUR/USD, GBP/USD, USD/INR, USD/JPY

",

"The R implementation reproduced the available signal distributions
and signal-direction statistics and generated signal visualizations.

",

"VISUALIZATION
",
"-------------
",
"The R implementation generated:
",
"- Signal distribution visualization
",
"- EUR/USD price and signal visualization
",
"- Monte Carlo portfolio-return distribution visualization

",

"RANDOM FOREST
",
"-------------
",
"Random Forest was evaluated using a chronological train/test split
and a leakage-free next-bar direction target.

",
"Random Forest accuracy: ",
sprintf("%.4f", rf_accuracy),
"

",
"RANDOM FOREST MAJORITY BASELINE
",
"-------------------------------
",
"Majority baseline accuracy: ",
sprintf("%.4f", baseline_accuracy),
"

",

"The Random Forest result was approximately equal to the majority
baseline. Therefore, this experiment does not provide evidence that
the Random Forest achieved useful predictive improvement over the
simple baseline.

",

"XGBOOST
",
"-------
",
"XGBoost was implemented using the native R xgboost interface.

",
"XGBoost accuracy: ",
sprintf("%.4f", xgb_accuracy),
"

",

"XGBoost performed below the majority baseline in this experiment.

",

"IMPORTANT MACHINE-LEARNING LIMITATION
",
"-------------------------------------
",
"The earlier same-bar experiment that produced extremely high
accuracy was not used as the final result because the target was
derived from the existing signal system and included signal-derived
information among the predictors.

",

"The final experiment instead predicts the next-bar direction using
features available at the current observation. This is a more
defensible evaluation design.

",

"MONTE CARLO SIMULATION
",
"----------------------
",
"A 100,000-simulation multi-pair Monte Carlo experiment was performed
using the historical five-pair return structure.

",
"95% Monte Carlo VaR: $",
sprintf("%.2f", mc_var_95),
"
",
"99% Monte Carlo VaR: $",
sprintf("%.2f", mc_var_99),
"
",
"95% Monte Carlo CVaR: $",
sprintf("%.2f", mc_cvar_95),
"
",
"99% Monte Carlo CVaR: $",
sprintf("%.2f", mc_cvar_99),
"

",

"SHINY DASHBOARD
",
"---------------
",
"An R Shiny dashboard prototype was successfully created.

",
"The dashboard includes:
",
"- Currency-pair selection
",
"- Adjustable recent-observation window
",
"- Interactive price chart
",
"- BUY/STRONG_BUY signal markers
",
"- SELL/STRONG_SELL signal markers
",
"- Monte Carlo VaR and CVaR table
",
"- R model comparison table
",
"- Latest signal information

",

"OVERALL CONCLUSION
",
"------------------
",
"Day 9 successfully reproduced the requested R implementation
workflow.

",

"The signal-generation and visualization components work correctly,
the Monte Carlo risk engine produces reproducible results, and the
Shiny dashboard provides an interactive prototype.

",

"For the leakage-free next-bar prediction experiment, neither Random
Forest nor XGBoost demonstrated predictive improvement over the
majority baseline on the available test period.

",

"This result should be interpreted as an empirical finding of the
current feature set, target definition, and historical sample, not as
evidence that machine learning cannot be useful for FX prediction.

",

"LIMITATIONS
",
"-----------
",
"1. The machine-learning experiment uses the available project
historical data and a specific next-bar classification target.

",
"2. The model comparison uses a single chronological holdout rather
than extensive walk-forward optimization.

",
"3. Monte Carlo simulation uses a multivariate distribution based on
historical return statistics and therefore depends on those
assumptions.

",
"4. The Shiny application is a prototype rather than a production
real-time trading system.

",

"DAY 9 STATUS
",
"------------
",
"R signal generation: COMPLETE
",
"R visualization: COMPLETE
",
"Random Forest: COMPLETE
",
"XGBoost: COMPLETE
",
"Monte Carlo: COMPLETE
",
"Shiny dashboard: COMPLETE
"

)

# ------------------------------------------------------------
# Save conclusions
# ------------------------------------------------------------

writeLines(
  day9_conclusions,
  file.path(
    output_dir,
    "day9_conclusions.txt"
  )
)

cat(
  "========== DAY 9 CONCLUSIONS SAVED ==========\n"
)

cat(
  "outputs/day9/day9_conclusions.txt\n"
)

cat(
  "=============================================\n"
)