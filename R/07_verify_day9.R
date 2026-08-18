# ============================================================
# DAY 9 - STEP 20
# FINAL OUTPUT VERIFICATION
# ============================================================

expected_files <- c(

  # R signal generation
  "outputs/day9/day9_r_signal_distribution.csv",
  "outputs/day9/day9_r_signal_direction_distribution.csv",
  "outputs/day9/day9_r_signal_percentages.csv",
  "outputs/day9/day9_r_direction_percentages.csv",
  "outputs/day9/day9_r_signal_strength_summary.csv",

  # Visualizations
  "outputs/day9/day9_r_signal_distribution.png",
  "outputs/day9/day9_r_eurusd_price_signals.png",
  "outputs/day9/day9_r_monte_carlo_distribution.png",

  # Random Forest
  "outputs/day9/day9_r_random_forest_metrics.csv",
  "outputs/day9/day9_r_random_forest_class_metrics.csv",
  "outputs/day9/day9_r_random_forest_feature_importance.csv",
  "outputs/day9/day9_r_random_forest_predictions.csv",
  "outputs/day9/day9_r_random_forest_split.csv",

  # XGBoost
  "outputs/day9/day9_r_xgboost_metrics.csv",
  "outputs/day9/day9_r_xgboost_feature_importance.csv",
  "outputs/day9/day9_r_xgboost_predictions.csv",

  # Model comparison
  "outputs/day9/day9_r_model_comparison.csv",

  # Monte Carlo
  "outputs/day9/day9_r_monte_carlo_results.csv",
  "outputs/day9/day9_r_monte_carlo_simulations.csv",

  # Consolidated results
  "outputs/day9/day9_r_consolidated_results.csv",

  # Conclusions and report
  "outputs/day9/day9_conclusions.txt",
  "outputs/day9/day9_r_implementation_report.md",

  # Shiny application
  "R/app.R"
)

cat(
  "========== DAY 9 OUTPUT VERIFICATION ==========\n"
)

all_present <- TRUE

for (file_path in expected_files) {

  exists <- file.exists(
    file_path
  )

  status <- ifelse(
    exists,
    "OK",
    "MISSING"
  )

  cat(
    sprintf(
      "%-8s %s\n",
      status,
      file_path
    )
  )

  if (!exists) {
    all_present <- FALSE
  }
}

cat(
  "===============================================\n"
)

if (all_present) {

  cat(
    "All expected Day 9 files are present.\n"
  )

} else {

  cat(
    "Some Day 9 files are missing.\n"
  )

}