# ============================================================
# DAY 9 - STEP 6
# R SIGNAL GENERATION
# ============================================================

library(tidyverse)

# ------------------------------------------------------------
# Project paths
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
# Load Day 3 dataset
# ------------------------------------------------------------

fx_data <- read_csv(
  input_file,
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Basic preparation
# ------------------------------------------------------------

fx_data <- fx_data %>%
  arrange(
    PairName,
    DateTime
  )

# ------------------------------------------------------------
# Verify required columns
# ------------------------------------------------------------

required_columns <- c(
  "DateTime",
  "PairName",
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
  "CompositeScore",
  "CompositeSignal",
  "SignalDirection"
)

missing_columns <- setdiff(
  required_columns,
  names(fx_data)
)

if (length(missing_columns) > 0) {

  stop(
    paste(
      "Missing required columns:",
      paste(
        missing_columns,
        collapse = ", "
      )
    )
  )
}

# ------------------------------------------------------------
# Dataset summary
# ------------------------------------------------------------

cat(
  "========== DAY 9 R SIGNAL DATA ==========\n"
)

cat(
  "Rows:",
  nrow(fx_data),
  "\n"
)

cat(
  "Columns:",
  ncol(fx_data),
  "\n"
)

cat(
  "Pairs:\n"
)

print(
  table(
    fx_data$PairName
  )
)

cat(
  "\nDate range:\n"
)

cat(
  as.character(
    min(fx_data$DateTime, na.rm = TRUE)
  ),
  "to",
  as.character(
    max(fx_data$DateTime, na.rm = TRUE)
  ),
  "\n"
)

# ------------------------------------------------------------
# Signal distribution
# ------------------------------------------------------------

signal_distribution <- fx_data %>%
  count(
    PairName,
    CompositeSignal,
    name = "Count"
  ) %>%
  arrange(
    PairName,
    desc(Count)
  )

cat(
  "\n========== SIGNAL DISTRIBUTION ==========\n"
)

print(
  signal_distribution
)

# ------------------------------------------------------------
# Signal direction distribution
# ------------------------------------------------------------

direction_distribution <- fx_data %>%
  count(
    PairName,
    SignalDirection,
    name = "Count"
  ) %>%
  arrange(
    PairName,
    desc(Count)
  )

cat(
  "\n========== SIGNAL DIRECTION ==========\n"
)

print(
  direction_distribution
)

# ------------------------------------------------------------
# Save R signal outputs
# ------------------------------------------------------------

write_csv(
  signal_distribution,
  file.path(
    output_dir,
    "day9_r_signal_distribution.csv"
  )
)

write_csv(
  direction_distribution,
  file.path(
    output_dir,
    "day9_r_signal_direction_distribution.csv"
  )
)

cat(
  "\nSaved R signal outputs.\n"
)

cat(
  "outputs/day9/day9_r_signal_distribution.csv\n"
)

cat(
  "outputs/day9/day9_r_signal_direction_distribution.csv\n"
)

cat(
  "=========================================\n"
)
# ============================================================
# DAY 9 - STEP 7
# R SIGNAL STATISTICS
# ============================================================

# ------------------------------------------------------------
# Signal percentage by pair
# ------------------------------------------------------------

signal_percentages <- fx_data %>%
  filter(
    !is.na(CompositeSignal)
  ) %>%
  count(
    PairName,
    CompositeSignal,
    name = "Count"
  ) %>%
  group_by(
    PairName
  ) %>%
  mutate(
    Percentage = (
      Count / sum(Count)
    ) * 100
  ) %>%
  ungroup()

cat(
  "\n========== SIGNAL PERCENTAGES ==========\n"
)

print(
  signal_percentages
)

# ------------------------------------------------------------
# Direction percentages by pair
# ------------------------------------------------------------

direction_percentages <- fx_data %>%
  filter(
    !is.na(SignalDirection)
  ) %>%
  count(
    PairName,
    SignalDirection,
    name = "Count"
  ) %>%
  group_by(
    PairName
  ) %>%
  mutate(
    Percentage = (
      Count / sum(Count)
    ) * 100
  ) %>%
  ungroup()

cat(
  "\n========== DIRECTION PERCENTAGES ==========\n"
)

print(
  direction_percentages
)

# ------------------------------------------------------------
# Signal strength summary
# ------------------------------------------------------------

signal_strength_summary <- fx_data %>%
  filter(
    !is.na(CompositeSignal)
  ) %>%
  group_by(
    PairName
  ) %>%
  summarise(
    StrongBuy = sum(
      CompositeSignal == "STRONG_BUY"
    ),
    Buy = sum(
      CompositeSignal == "BUY"
    ),
    Hold = sum(
      CompositeSignal == "HOLD"
    ),
    Sell = sum(
      CompositeSignal == "SELL"
    ),
    StrongSell = sum(
      CompositeSignal == "STRONG_SELL"
    ),
    TotalSignals = n(),
    .groups = "drop"
  )

cat(
  "\n========== SIGNAL STRENGTH SUMMARY ==========\n"
)

print(
  signal_strength_summary
)

# ------------------------------------------------------------
# Save statistics
# ------------------------------------------------------------

write_csv(
  signal_percentages,
  file.path(
    output_dir,
    "day9_r_signal_percentages.csv"
  )
)

write_csv(
  direction_percentages,
  file.path(
    output_dir,
    "day9_r_direction_percentages.csv"
  )
)

write_csv(
  signal_strength_summary,
  file.path(
    output_dir,
    "day9_r_signal_strength_summary.csv"
  )
)

cat(
  "\nDay 9 R signal statistics saved.\n"
)

cat(
  "outputs/day9/day9_r_signal_percentages.csv\n"
)

cat(
  "outputs/day9/day9_r_direction_percentages.csv\n"
)

cat(
  "outputs/day9/day9_r_signal_strength_summary.csv\n"
)

cat(
  "============================================\n"
)
# ============================================================
# DAY 9 - STEP 8
# GGPlot2 SIGNAL VISUALIZATION
# ============================================================

# ------------------------------------------------------------
# Create ordered signal factor
# ------------------------------------------------------------

plot_data <- signal_percentages %>%
  mutate(
    CompositeSignal = factor(
      CompositeSignal,
      levels = c(
        "STRONG_BUY",
        "BUY",
        "HOLD",
        "SELL",
        "STRONG_SELL"
      )
    )
  )

# ------------------------------------------------------------
# Create signal distribution plot
# ------------------------------------------------------------

signal_plot <- ggplot(
  plot_data,
  aes(
    x = PairName,
    y = Percentage,
    fill = CompositeSignal
  )
) +
  geom_col(
    position = "stack"
  ) +
  labs(
    title = "FX Signal Distribution by Currency Pair",
    subtitle = "R implementation using Day 3 signal dataset",
    x = "Currency Pair",
    y = "Signal Percentage",
    fill = "Composite Signal"
  ) +
  theme_minimal(
    base_size = 12
  ) +
  theme(
    plot.title = element_text(
      face = "bold"
    ),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    ),
    legend.position = "bottom"
  )

# ------------------------------------------------------------
# Save high-resolution figure
# ------------------------------------------------------------

ggsave(
  filename = file.path(
    output_dir,
    "day9_r_signal_distribution.png"
  ),
  plot = signal_plot,
  width = 11,
  height = 7,
  dpi = 300
)

cat(
  "\n========== R VISUALIZATION SAVED ==========\n"
)

cat(
  "outputs/day9/day9_r_signal_distribution.png\n"
)

cat(
  "===========================================\n"
)
# ============================================================
# DAY 9 - STEP 9
# PRICE + SIGNAL VISUALIZATION
# ============================================================

# ------------------------------------------------------------
# Select EUR/USD for visualization
# ------------------------------------------------------------

eurusd_plot_data <- fx_data %>%
  filter(
    PairName == "EUR/USD"
  ) %>%
  arrange(
    DateTime
  ) %>%
  filter(
    !is.na(CompositeSignal)
  )

# ------------------------------------------------------------
# Keep only actionable signals
# ------------------------------------------------------------

eurusd_plot_data <- eurusd_plot_data %>%
  mutate(
    SignalType = case_when(
      CompositeSignal %in% c(
        "BUY",
        "STRONG_BUY"
      ) ~ "BUY",

      CompositeSignal %in% c(
        "SELL",
        "STRONG_SELL"
      ) ~ "SELL",

      TRUE ~ "HOLD"
    )
  )

# ------------------------------------------------------------
# Create price chart
# ------------------------------------------------------------

price_signal_plot <- ggplot(
  eurusd_plot_data,
  aes(
    x = DateTime,
    y = Close
  )
) +

  geom_line(
    linewidth = 0.35
  ) +

  geom_point(
    data = subset(
      eurusd_plot_data,
      SignalType == "BUY"
    ),
    size = 1.2,
    shape = 24
  ) +

  geom_point(
    data = subset(
      eurusd_plot_data,
      SignalType == "SELL"
    ),
    size = 1.2,
    shape = 25
  ) +

  labs(
    title = "EUR/USD Price with R Signal Markers",
    subtitle = "BUY/STRONG_BUY and SELL/STRONG_SELL signals",
    x = "Date",
    y = "EUR/USD Close",
    caption = "Day 9 R implementation"
  ) +

  theme_minimal(
    base_size = 12
  ) +

  theme(
    plot.title = element_text(
      face = "bold"
    ),
    axis.text.x = element_text(
      angle = 45,
      hjust = 1
    )
  )

# ------------------------------------------------------------
# Save visualization
# ------------------------------------------------------------

ggsave(
  filename = file.path(
    output_dir,
    "day9_r_eurusd_price_signals.png"
  ),
  plot = price_signal_plot,
  width = 12,
  height = 7,
  dpi = 300
)

cat(
  "\n========== PRICE SIGNAL PLOT SAVED ==========\n"
)

cat(
  "outputs/day9/day9_r_eurusd_price_signals.png\n"
)

cat(
  "=============================================\n"
)