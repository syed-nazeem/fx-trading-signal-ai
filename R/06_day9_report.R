# ============================================================
# DAY 9 - STEP 19
# FINAL R IMPLEMENTATION REPORT
# ============================================================

library(tidyverse)

output_dir <- "outputs/day9"

# ------------------------------------------------------------
# Load saved results
# ------------------------------------------------------------

summary_data <- read_csv(
  file.path(
    output_dir,
    "day9_r_consolidated_results.csv"
  ),
  show_col_types = FALSE
)

model_comparison <- read_csv(
  file.path(
    output_dir,
    "day9_r_model_comparison.csv"
  ),
  show_col_types = FALSE
)

monte_carlo <- read_csv(
  file.path(
    output_dir,
    "day9_r_monte_carlo_results.csv"
  ),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Extract values
# ------------------------------------------------------------

rf_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Section == "Random Forest"
  ]
)

xgb_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Section == "XGBoost"
  ]
)

baseline_accuracy <- as.numeric(
  summary_data$Value[
    summary_data$Section == "Majority Baseline"
  ]
)

mc95 <- monte_carlo %>%
  filter(
    Confidence == 0.95
  )

mc99 <- monte_carlo %>%
  filter(
    Confidence == 0.99
  )

# ------------------------------------------------------------
# Report text
# ------------------------------------------------------------

report <- paste0(

"# DAY 9 — R IMPLEMENTATION REPORT\n\n",

"## 1. Objective\n\n",
"Day 9 implemented the required R components of the FX Trading ",
"Signal AI project: signal generation and statistics, machine-learning ",
"models, Monte Carlo simulation, ggplot2 visualizations, and an R Shiny ",
"dashboard prototype.\n\n",

"## 2. R Environment\n\n",
"- R version: 4.6.1\n",
"- tidyverse\n",
"- caret\n",
"- xgboost\n",
"- shiny\n",
"- ggplot2\n\n",

"## 3. R Signal Generation\n\n",
"The existing Day 3 signal dataset was loaded into R using tidyverse. ",
"The dataset contains 59,492 observations across five FX pairs.\n\n",
"Pairs:\n\n",
"- AUD/USD\n",
"- EUR/USD\n",
"- GBP/USD\n",
"- USD/INR\n",
"- USD/JPY\n\n",

"The R workflow reproduced signal distributions and signal-direction ",
"statistics and generated publication-quality visualizations.\n\n",

"## 4. Visualizations\n\n",
"The following figures were produced:\n\n",
"- `day9_r_signal_distribution.png`\n",
"- `day9_r_eurusd_price_signals.png`\n",
"- `day9_r_monte_carlo_distribution.png`\n\n",

"The Shiny dashboard also displays BUY/STRONG_BUY and ",
"SELL/STRONG_SELL markers on the selected pair's price chart.\n\n",

"## 5. Random Forest\n\n",
"A leakage-free next-bar direction target was created from the next ",
"hour's price movement. The chronological split used 80% of the data ",
"for training and 20% for testing.\n\n",
"Random Forest accuracy: ",
sprintf("%.2f%%", rf_accuracy * 100),
"\n\n",
"Majority baseline accuracy: ",
sprintf("%.2f%%", baseline_accuracy * 100),
"\n\n",
"The Random Forest result is approximately equal to the majority ",
"baseline and therefore does not demonstrate meaningful predictive ",
"improvement in this experiment.\n\n",

"## 6. XGBoost\n\n",
"XGBoost was implemented using the native R xgboost interface because ",
"the installed xgboost version was incompatible with caret's xgbTree ",
"wrapper.\n\n",
"XGBoost accuracy: ",
sprintf("%.2f%%", xgb_accuracy * 100),
"\n\n",
"XGBoost performed below the majority-class baseline in this experiment.\n\n",

"## 7. Model Comparison\n\n",

"| Model | Accuracy | Kappa |\n",
"|---|---:|---:|\n",

paste0(
  "| Random Forest | ",
  sprintf(
    "%.2f%%",
    model_comparison$Accuracy[
      model_comparison$Model == "Random Forest"
    ][1] * 100
  ),
  " | ",
  sprintf(
    "%.4f",
    model_comparison$Kappa[
      model_comparison$Model == "Random Forest"
    ][1]
  ),
  " |\n"
),

paste0(
  "| XGBoost | ",
  sprintf(
    "%.2f%%",
    model_comparison$Accuracy[
      model_comparison$Model == "XGBoost"
    ][1] * 100
  ),
  " | ",
  sprintf(
    "%.4f",
    model_comparison$Kappa[
      model_comparison$Model == "XGBoost"
    ][1]
  ),
  " |\n"
),

paste0(
  "| Majority Baseline | ",
  sprintf(
    "%.2f%%",
    model_comparison$Accuracy[
      model_comparison$Model == "Majority Baseline"
    ][1] * 100
  ),
  " | — |\n\n"
),

"## 8. Monte Carlo Simulation\n\n",
"A 100,000-simulation correlated five-pair Monte Carlo experiment was ",
"performed using the historical return mean vector and covariance matrix.\n\n",

"95% Monte Carlo VaR: $",
sprintf(
  "%.2f",
  mc95$VaR_USD[1]
),
"\n\n",

"99% Monte Carlo VaR: $",
sprintf(
  "%.2f",
  mc99$VaR_USD[1]
),
"\n\n",

"95% Monte Carlo CVaR: $",
sprintf(
  "%.2f",
  mc95$CVaR_USD[1]
),
"\n\n",

"99% Monte Carlo CVaR: $",
sprintf(
  "%.2f",
  mc99$CVaR_USD[1]
),
"\n\n",

"## 9. Shiny Dashboard\n\n",
"The R Shiny prototype provides:\n\n",
"- Currency-pair selection\n",
"- Adjustable recent-observation window\n",
"- Interactive price chart\n",
"- BUY and SELL signal markers\n",
"- Monte Carlo VaR/CVaR table\n",
"- R model comparison table\n",
"- Latest signal information\n\n",

"## 10. Final Conclusion\n\n",
"Day 9 successfully implemented the requested R workflow. ",
"The signal-generation and visualization components reproduce the ",
"available project data, the Monte Carlo engine produces reproducible ",
"risk estimates, and the Shiny dashboard provides an interactive ",
"prototype.\n\n",

"The leakage-free next-bar prediction experiment did not demonstrate ",
"predictive improvement over the majority baseline. This result should ",
"be interpreted as an empirical finding for the current feature set, ",
"target definition, and historical sample rather than as a general ",
"statement that machine learning cannot be useful for FX prediction.\n\n",

"## 11. Limitations\n\n",
"- The ML experiment uses a specific next-bar classification target.\n",
"- The model comparison uses one chronological holdout period.\n",
"- Monte Carlo results depend on the historical distribution and ",
"covariance assumptions.\n",
"- The Shiny application is a prototype, not a production real-time ",
"trading system.\n"
)

# ------------------------------------------------------------
# Save report
# ------------------------------------------------------------

writeLines(
  report,
  file.path(
    output_dir,
    "day9_r_implementation_report.md"
  )
)

cat(
  "========== DAY 9 R REPORT CREATED ==========\n"
)

cat(
  "File: outputs/day9/day9_r_implementation_report.md\n"
)

cat(
  "Characters:",
  nchar(report),
  "\n"
)

cat(
  "=============================================\n"
)