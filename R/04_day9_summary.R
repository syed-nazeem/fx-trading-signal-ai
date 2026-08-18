# ============================================================
# DAY 9 - STEP 17
# R CONSOLIDATED RESULTS
# ============================================================

library(tidyverse)

output_dir <- "outputs/day9"

# ------------------------------------------------------------
# Load model comparison
# ------------------------------------------------------------

model_comparison <- read_csv(
  file.path(
    output_dir,
    "day9_r_model_comparison.csv"
  ),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Load Monte Carlo results
# ------------------------------------------------------------

monte_carlo <- read_csv(
  file.path(
    output_dir,
    "day9_r_monte_carlo_results.csv"
  ),
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Extract model results
# ------------------------------------------------------------

rf_row <- model_comparison %>%
  filter(
    Model == "Random Forest"
  ) %>%
  slice(1)

xgb_row <- model_comparison %>%
  filter(
    Model == "XGBoost"
  ) %>%
  slice(1)

baseline_row <- model_comparison %>%
  filter(
    Model == "Majority Baseline"
  ) %>%
  slice(1)

# ------------------------------------------------------------
# Extract Monte Carlo values
# ------------------------------------------------------------

mc95 <- monte_carlo %>%
  filter(
    Confidence == 0.95
  ) %>%
  slice(1)

mc99 <- monte_carlo %>%
  filter(
    Confidence == 0.99
  ) %>%
  slice(1)

# ------------------------------------------------------------
# Consolidated summary
# ------------------------------------------------------------

day9_summary <- tibble(

  Section = c(
    "Signal Generation",
    "Signal Generation",
    "Random Forest",
    "XGBoost",
    "Majority Baseline",
    "Monte Carlo VaR",
    "Monte Carlo VaR",
    "Monte Carlo CVaR",
    "Monte Carlo CVaR",
    "Shiny Dashboard"
  ),

  Metric = c(
    "Dataset Rows",
    "Currency Pairs",
    "Accuracy",
    "Accuracy",
    "Accuracy",
    "95% VaR USD",
    "99% VaR USD",
    "95% CVaR USD",
    "99% CVaR USD",
    "Status"
  ),

  Value = c(
    59492,
    5,
    rf_row$Accuracy,
    xgb_row$Accuracy,
    baseline_row$Accuracy,
    mc95$VaR_USD,
    mc99$VaR_USD,
    mc95$CVaR_USD,
    mc99$CVaR_USD,
    "Completed"
  )

)

# ------------------------------------------------------------
# Print
# ------------------------------------------------------------

cat(
  "========== DAY 9 R CONSOLIDATED RESULTS ==========\n"
)

print(
  day9_summary
)

# ------------------------------------------------------------
# Save
# ------------------------------------------------------------

write_csv(
  day9_summary,
  file.path(
    output_dir,
    "day9_r_consolidated_results.csv"
  )
)

cat(
  "\nSaved:\n"
)

cat(
  "outputs/day9/day9_r_consolidated_results.csv\n"
)

cat(
  "=================================================\n"
)