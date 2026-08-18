# ============================================================
# DAY 9 - R MACHINE LEARNING MODELS
# RANDOM FOREST USING CARET
# LEAKAGE-FREE NEXT-BAR DIRECTION PREDICTION
# ============================================================

library(tidyverse)
library(caret)

# ------------------------------------------------------------
# Paths
# ------------------------------------------------------------

input_file <- "outputs/day3_signal_dataset.csv"
output_dir <- "outputs/day9"

if (!dir.exists(output_dir)) {
  dir.create(
    output_dir,
    recursive = TRUE
  )
}

# ------------------------------------------------------------
# Load dataset
# ------------------------------------------------------------

fx_data <- read_csv(
  input_file,
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Sort correctly within each currency pair
# ------------------------------------------------------------

fx_data <- fx_data %>%
  mutate(
    DateTime = as.POSIXct(
      DateTime,
      tz = "UTC"
    )
  ) %>%
  arrange(
    PairName,
    DateTime
  )

# ------------------------------------------------------------
# Create FUTURE one-bar return
#
# Target is based on the NEXT close relative to CURRENT close.
# This avoids using current signal direction as the target.
# ------------------------------------------------------------

ml_data <- fx_data %>%
  group_by(
    PairName
  ) %>%
  mutate(
    FutureClose = lead(
      Close
    ),

    FutureReturn = (
      FutureClose / Close
    ) - 1,

    Target = case_when(
      FutureReturn > 0 ~ "BUY",
      FutureReturn < 0 ~ "SELL",
      TRUE ~ "HOLD"
    )
  ) %>%
  ungroup() %>%
  mutate(
    Target = factor(
      Target,
      levels = c(
        "SELL",
        "HOLD",
        "BUY"
      )
    )
  )

# ------------------------------------------------------------
# Predictive features
#
# IMPORTANT:
# Do NOT use:
# CompositeSignal
# SignalDirection
# PreviousDirection
# Transition
# LongEntry
# LongExit
# ShortEntry
# ShortExit
# CompositeScore
#
# These are outputs of the signal system and could leak target
# information into the ML model.
# ------------------------------------------------------------

feature_columns <- c(
  "Open",
  "High",
  "Low",
  "Close",
  "Volume",
  "SMA_10",
  "SMA_50",
  "EMA_10",
  "EMA_50",
  "RSI_14",
  "MACD",
  "MACD_Signal",
  "MACD_Hist",
  "BB_Middle",
  "BB_Upper",
  "BB_Lower",
  "ATR_14",
  "Ichimoku_Tenkan",
  "Ichimoku_Kijun",
  "Ichimoku_SenkouA",
  "Ichimoku_SenkouB",
  "Ichimoku_Chikou"
)

# ------------------------------------------------------------
# Keep only features that exist
# ------------------------------------------------------------

feature_columns <- intersect(
  feature_columns,
  names(ml_data)
)

# ------------------------------------------------------------
# Build model dataset
# ------------------------------------------------------------

model_data <- ml_data %>%
  select(
    DateTime,
    PairName,
    all_of(feature_columns),
    Target
  ) %>%
  drop_na()

# ------------------------------------------------------------
# Basic dataset report
# ------------------------------------------------------------

cat(
  "========== DAY 9 R ML DATA ==========\n"
)

cat(
  "Rows:",
  nrow(model_data),
  "\n"
)

cat(
  "Features:",
  length(feature_columns),
  "\n"
)

cat(
  "\nFeature list:\n"
)

print(
  feature_columns
)

cat(
  "\nTarget distribution:\n"
)

print(
  table(
    model_data$Target
  )
)

cat(
  "\nDate range:\n"
)

cat(
  as.character(
    min(
      model_data$DateTime,
      na.rm = TRUE
    )
  ),
  "to",
  as.character(
    max(
      model_data$DateTime,
      na.rm = TRUE
    )
  ),
  "\n"
)

# ------------------------------------------------------------
# Chronological 80/20 split
#
# The cutoff is determined from TIME, not row order.
# This prevents future observations from entering training.
# ------------------------------------------------------------

date_cutoff <- quantile(
  model_data$DateTime,
  probs = 0.80,
  names = FALSE
)

train_data <- model_data %>%
  filter(
    DateTime <= date_cutoff
  )

test_data <- model_data %>%
  filter(
    DateTime > date_cutoff
  )

# ------------------------------------------------------------
# Remove date/pair columns from model frame
# PairName is retained as a categorical predictor.
# ------------------------------------------------------------

train_model <- train_data %>%
  select(
    -DateTime
  )

test_model <- test_data %>%
  select(
    -DateTime
  )

# ------------------------------------------------------------
# Report split
# ------------------------------------------------------------

cat(
  "\n========== CHRONOLOGICAL SPLIT ==========\n"
)

cat(
  "Cutoff:",
  as.character(
    date_cutoff
  ),
  "\n"
)

cat(
  "Training rows:",
  nrow(train_model),
  "\n"
)

cat(
  "Testing rows:",
  nrow(test_model),
  "\n"
)

cat(
  "\nTraining target distribution:\n"
)

print(
  table(
    train_model$Target
  )
)

cat(
  "\nTesting target distribution:\n"
)

print(
  table(
    test_model$Target
  )
)

# ------------------------------------------------------------
# Random Forest configuration
# ------------------------------------------------------------

set.seed(42)

train_control <- trainControl(
  method = "none",
  savePredictions = "final"
)

# Square-root rule for mtry
numeric_feature_count <- length(
  feature_columns
)

rf_mtry <- max(
  1,
  floor(
    sqrt(
      numeric_feature_count
    )
  )
)

cat(
  "\n========== RANDOM FOREST ==========\n"
)

cat(
  "mtry:",
  rf_mtry,
  "\n"
)

cat(
  "ntree:",
  100,
  "\n"
)

# ------------------------------------------------------------
# Train Random Forest using caret
# ------------------------------------------------------------

rf_model <- train(
  Target ~ .,
  data = train_model,
  method = "rf",
  trControl = train_control,
  metric = "Accuracy",
  tuneGrid = data.frame(
    mtry = rf_mtry
  ),
  importance = TRUE,
  ntree = 100
)

# ------------------------------------------------------------
# Test predictions
# ------------------------------------------------------------

rf_predictions <- predict(
  rf_model,
  newdata = test_model
)

# ------------------------------------------------------------
# Confusion matrix
# ------------------------------------------------------------

rf_confusion <- confusionMatrix(
  rf_predictions,
  test_model$Target
)

cat(
  "\n========== RANDOM FOREST RESULTS ==========\n"
)

print(
  rf_confusion
)

# ------------------------------------------------------------
# Extract overall metrics
# ------------------------------------------------------------

rf_accuracy <- unname(
  rf_confusion$overall[
    "Accuracy"
  ]
)

rf_kappa <- unname(
  rf_confusion$overall[
    "Kappa"
  ]
)

# ------------------------------------------------------------
# Extract class metrics
# ------------------------------------------------------------

rf_by_class <- as.data.frame(
  rf_confusion$byClass
)

rf_by_class <- rf_by_class %>%
  rownames_to_column(
    "Class"
  )

# Rename important columns if available
rf_by_class <- rf_by_class %>%
  select(
    Class,
    everything()
  )

# ------------------------------------------------------------
# Overall model metrics table
# ------------------------------------------------------------

rf_metrics <- tibble(
  Model = "Random Forest",
  Accuracy = rf_accuracy,
  Kappa = rf_kappa,
  TrainRows = nrow(train_model),
  TestRows = nrow(test_model),
  Features = length(feature_columns),
  Trees = 100,
  Mtry = rf_mtry
)

cat(
  "\n========== OVERALL MODEL METRICS ==========\n"
)

print(
  rf_metrics
)

# ------------------------------------------------------------
# Variable importance
# ------------------------------------------------------------

rf_importance <- varImp(
  rf_model,
  scale = TRUE
)

rf_importance_table <- as.data.frame(
  rf_importance$importance
) %>%
  rownames_to_column(
    "Feature"
  )

# ------------------------------------------------------------
# Robust importance ranking
# ------------------------------------------------------------

importance_columns <- setdiff(
  names(
    rf_importance_table
  ),
  "Feature"
)

if (
  "Overall" %in%
  names(rf_importance_table)
) {

  rf_importance_table <- rf_importance_table %>%
    mutate(
      ImportanceScore = Overall
    )

} else {

  rf_importance_table <- rf_importance_table %>%
    mutate(
      ImportanceScore = rowMeans(
        across(
          all_of(
            importance_columns
          )
        ),
        na.rm = TRUE
      )
    )
}

rf_importance_table <- rf_importance_table %>%
  arrange(
    desc(
      ImportanceScore
    )
  )

cat(
  "\n========== FEATURE IMPORTANCE ==========\n"
)

print(
  rf_importance_table
)

# ------------------------------------------------------------
# Save model metrics
# ------------------------------------------------------------

write_csv(
  rf_metrics,
  file.path(
    output_dir,
    "day9_r_random_forest_metrics.csv"
  )
)

# ------------------------------------------------------------
# Save class-level metrics
# ------------------------------------------------------------

write_csv(
  rf_by_class,
  file.path(
    output_dir,
    "day9_r_random_forest_class_metrics.csv"
  )
)

# ------------------------------------------------------------
# Save feature importance
# ------------------------------------------------------------

write_csv(
  rf_importance_table,
  file.path(
    output_dir,
    "day9_r_random_forest_feature_importance.csv"
  )
)

# ------------------------------------------------------------
# Save predictions for auditing
# ------------------------------------------------------------

prediction_output <- test_data %>%
  select(
    DateTime,
    PairName,
    Target
  ) %>%
  mutate(
    Predicted = rf_predictions,
    Correct = (
      Target == Predicted
    )
  )

write_csv(
  prediction_output,
  file.path(
    output_dir,
    "day9_r_random_forest_predictions.csv"
  )
)

# ------------------------------------------------------------
# Save training/test metadata
# ------------------------------------------------------------

split_summary <- tibble(
  Split = c(
    "Training",
    "Testing"
  ),
  Rows = c(
    nrow(train_model),
    nrow(test_model)
  ),
  StartDate = c(
    min(
      train_data$DateTime
    ),
    min(
      test_data$DateTime
    )
  ),
  EndDate = c(
    max(
      train_data$DateTime
    ),
    max(
      test_data$DateTime
    )
  )
)

write_csv(
  split_summary,
  file.path(
    output_dir,
    "day9_r_random_forest_split.csv"
  )
)

# ------------------------------------------------------------
# Final status
# ------------------------------------------------------------

cat(
  "\n========== R RANDOM FOREST OUTPUTS ==========\n"
)

cat(
  "outputs/day9/day9_r_random_forest_metrics.csv\n"
)

cat(
  "outputs/day9/day9_r_random_forest_class_metrics.csv\n"
)

cat(
  "outputs/day9/day9_r_random_forest_feature_importance.csv\n"
)

cat(
  "outputs/day9/day9_r_random_forest_predictions.csv\n"
)

cat(
  "outputs/day9/day9_r_random_forest_split.csv\n"
)

cat(
  "=============================================\n"
)
# ============================================================
# DAY 9 - STEP 11
# XGBOOST
# NATIVE R XGBOOST IMPLEMENTATION
# ============================================================

library(xgboost)

cat(
  "\n========== XGBOOST ==========\n"
)

# ------------------------------------------------------------
# Prepare numeric feature matrices
# ------------------------------------------------------------

xgb_features <- feature_columns

# One-hot encode PairName
xgb_formula <- as.formula(
  paste(
    "~",
    paste(
      c("PairName", xgb_features),
      collapse = " + "
    ),
    "-1"
  )
)

x_train <- model.matrix(
  xgb_formula,
  data = train_model
)

x_test <- model.matrix(
  xgb_formula,
  data = test_model
)

# ------------------------------------------------------------
# Convert target labels to numeric classes
#
# SELL = 0
# HOLD = 1
# BUY  = 2
# ------------------------------------------------------------

y_train <- as.integer(
  train_model$Target
) - 1

y_test <- as.integer(
  test_model$Target
) - 1

# ------------------------------------------------------------
# XGBoost matrices
# ------------------------------------------------------------

dtrain <- xgb.DMatrix(
  data = x_train,
  label = y_train
)

dtest <- xgb.DMatrix(
  data = x_test,
  label = y_test
)

# ------------------------------------------------------------
# Parameters
# ------------------------------------------------------------

xgb_params <- list(
  objective = "multi:softprob",
  num_class = 3,
  eval_metric = "mlogloss",
  max_depth = 4,
  eta = 0.05,
  gamma = 0,
  subsample = 0.8,
  colsample_bytree = 0.8,
  min_child_weight = 1
)

# ------------------------------------------------------------
# Train XGBoost
# ------------------------------------------------------------

set.seed(42)

xgb_model <- xgb.train(
  params = xgb_params,
  data = dtrain,
  nrounds = 100,
  verbose = 0
)

# ------------------------------------------------------------
# Predict probabilities
# ------------------------------------------------------------

xgb_probabilities <- predict(
  xgb_model,
  dtest
)

# Convert flat output to matrix
xgb_probabilities <- matrix(
  xgb_probabilities,
  ncol = 3,
  byrow = TRUE
)

# ------------------------------------------------------------
# Convert probabilities to class labels
# ------------------------------------------------------------

xgb_class_index <- max.col(
  xgb_probabilities
) - 1

xgb_predictions <- factor(
  c(
    "SELL",
    "HOLD",
    "BUY"
  )[xgb_class_index + 1],
  levels = c(
    "SELL",
    "HOLD",
    "BUY"
  )
)

# ------------------------------------------------------------
# Confusion matrix
# ------------------------------------------------------------

xgb_confusion <- confusionMatrix(
  xgb_predictions,
  test_model$Target
)

cat(
  "\n========== XGBOOST RESULTS ==========\n"
)

print(
  xgb_confusion
)

# ------------------------------------------------------------
# Overall metrics
# ------------------------------------------------------------

xgb_accuracy <- unname(
  xgb_confusion$overall[
    "Accuracy"
  ]
)

xgb_kappa <- unname(
  xgb_confusion$overall[
    "Kappa"
  ]
)

xgb_metrics <- tibble(
  Model = "XGBoost",
  Accuracy = xgb_accuracy,
  Kappa = xgb_kappa,
  TrainRows = nrow(train_model),
  TestRows = nrow(test_model),
  Features = ncol(x_train),
  Trees = 100,
  MaxDepth = 4,
  Eta = 0.05
)

cat(
  "\n========== XGBOOST METRICS ==========\n"
)

print(
  xgb_metrics
)

# ------------------------------------------------------------
# XGBoost feature importance
# ------------------------------------------------------------

xgb_importance <- xgb.importance(
  model = xgb_model
)

cat(
  "\n========== XGBOOST FEATURE IMPORTANCE ==========\n"
)

print(
  xgb_importance
)

# ------------------------------------------------------------
# Save XGBoost metrics
# ------------------------------------------------------------

write_csv(
  xgb_metrics,
  file.path(
    output_dir,
    "day9_r_xgboost_metrics.csv"
  )
)

# ------------------------------------------------------------
# Save feature importance
# ------------------------------------------------------------

write_csv(
  as_tibble(
    xgb_importance
  ),
  file.path(
    output_dir,
    "day9_r_xgboost_feature_importance.csv"
  )
)

# ------------------------------------------------------------
# Save predictions
# ------------------------------------------------------------

xgb_prediction_output <- test_data %>%
  select(
    DateTime,
    PairName,
    Target
  ) %>%
  mutate(
    Predicted = xgb_predictions,
    Correct = (
      Target == Predicted
    )
  )

write_csv(
  xgb_prediction_output,
  file.path(
    output_dir,
    "day9_r_xgboost_predictions.csv"
  )
)

cat(
  "\n========== XGBOOST OUTPUTS ==========\n"
)

cat(
  "outputs/day9/day9_r_xgboost_metrics.csv\n"
)

cat(
  "outputs/day9/day9_r_xgboost_feature_importance.csv\n"
)

cat(
  "outputs/day9/day9_r_xgboost_predictions.csv\n"
)

cat(
  "=====================================\n"
)
# ============================================================
# DAY 9 - STEP 12
# R MODEL COMPARISON
# ============================================================

r_model_comparison <- bind_rows(
  rf_metrics %>%
    select(
      Model,
      Accuracy,
      Kappa
    ),

  xgb_metrics %>%
    select(
      Model,
      Accuracy,
      Kappa
    )
) %>%
  arrange(
    desc(Accuracy)
  )

cat(
  "\n========== R MODEL COMPARISON ==========\n"
)

print(
  r_model_comparison
)

# ------------------------------------------------------------
# Add baseline
# ------------------------------------------------------------

test_class_counts <- table(
  test_model$Target
)

baseline_accuracy <- max(
  prop.table(
    test_class_counts
  )
)

baseline_row <- tibble(
  Model = "Majority Baseline",
  Accuracy = baseline_accuracy,
  Kappa = NA_real_
)

r_model_comparison_with_baseline <- bind_rows(
  r_model_comparison,
  baseline_row
)

cat(
  "\n========== R MODEL VS BASELINE ==========\n"
)

print(
  r_model_comparison_with_baseline
)

# ------------------------------------------------------------
# Save comparison
# ------------------------------------------------------------

write_csv(
  r_model_comparison_with_baseline,
  file.path(
    output_dir,
    "day9_r_model_comparison.csv"
  )
)

cat(
  "\nR model comparison saved.\n"
)

cat(
  "outputs/day9/day9_r_model_comparison.csv\n"
)

cat(
  "========================================\n"
)