# ============================================================
# DAY 9 - STEP 13
# R MONTE CARLO FX PORTFOLIO SIMULATION
# ============================================================

library(tidyverse)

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
# Load data
# ------------------------------------------------------------

fx_data <- read_csv(
  input_file,
  show_col_types = FALSE
)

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
# Required pairs
# ------------------------------------------------------------

pairs <- c(
  "EUR/USD",
  "USD/JPY",
  "GBP/USD",
  "AUD/USD",
  "USD/INR"
)

# ------------------------------------------------------------
# Create close-price matrix
# ------------------------------------------------------------

price_matrix <- fx_data %>%
  filter(
    PairName %in% pairs
  ) %>%
  select(
    DateTime,
    PairName,
    Close
  ) %>%
  pivot_wider(
    names_from = PairName,
    values_from = Close
  ) %>%
  arrange(
    DateTime
  ) %>%
  select(
    DateTime,
    all_of(pairs)
  )

# ------------------------------------------------------------
# Calculate returns
# ------------------------------------------------------------

return_matrix <- price_matrix %>%
  arrange(
    DateTime
  )

for (pair in pairs) {

  return_matrix[[pair]] <- c(
    NA,
    diff(
      return_matrix[[pair]]
    ) /
      head(
        return_matrix[[pair]],
        -1
      )
  )
}

return_matrix <- return_matrix %>%
  select(
    -DateTime
  ) %>%
  drop_na()

# ------------------------------------------------------------
# Portfolio configuration
# ------------------------------------------------------------

initial_capital <- 100000

weights <- rep(
  0.20,
  length(pairs)
)

names(weights) <- pairs

# ------------------------------------------------------------
# Historical covariance and mean
# ------------------------------------------------------------

mean_returns <- colMeans(
  return_matrix
)

covariance_matrix <- cov(
  return_matrix
)

portfolio_mean <- as.numeric(
  sum(
    weights * mean_returns
  )
)

portfolio_variance <- as.numeric(
  t(weights) %*%
    covariance_matrix %*%
    weights
)

portfolio_sd <- sqrt(
  portfolio_variance
)

cat(
  "========== DAY 9 MONTE CARLO SETUP ==========\n"
)

cat(
  "Pairs:",
  length(pairs),
  "\n"
)

cat(
  "Observations:",
  nrow(return_matrix),
  "\n"
)

cat(
  "Portfolio mean return:",
  portfolio_mean,
  "\n"
)

cat(
  "Portfolio standard deviation:",
  portfolio_sd,
  "\n"
)

# ------------------------------------------------------------
# Monte Carlo configuration
# ------------------------------------------------------------

set.seed(42)

n_simulations <- 100000

# One-period simulation
# Multivariate normal approximation using historical
# mean and covariance.
# ------------------------------------------------------------

L <- chol(
  covariance_matrix
)

z <- matrix(
  rnorm(
    n_simulations * length(pairs)
  ),
  nrow = n_simulations,
  ncol = length(pairs)
)

simulated_returns <- sweep(
  z %*% t(L),
  2,
  mean_returns,
  "+"
)

# ------------------------------------------------------------
# Simulated portfolio returns
# ------------------------------------------------------------

simulated_portfolio_returns <- (
  simulated_returns %*%
    matrix(
      weights,
      ncol = 1
    )
)[, 1]

simulated_pnl <- (
  simulated_portfolio_returns *
    initial_capital
)

# ------------------------------------------------------------
# Monte Carlo VaR
# ------------------------------------------------------------

var_95_return <- -quantile(
  simulated_portfolio_returns,
  probs = 0.05
)

var_99_return <- -quantile(
  simulated_portfolio_returns,
  probs = 0.01
)

var_95_usd <- (
  var_95_return *
    initial_capital
)

var_99_usd <- (
  var_99_return *
    initial_capital
)

# ------------------------------------------------------------
# Monte Carlo CVaR
# ------------------------------------------------------------

tail_95 <- simulated_portfolio_returns[
  simulated_portfolio_returns <=
    -var_95_return
]

tail_99 <- simulated_portfolio_returns[
  simulated_portfolio_returns <=
    -var_99_return
]

cvar_95_return <- -mean(
  tail_95
)

cvar_99_return <- -mean(
  tail_99
)

cvar_95_usd <- (
  cvar_95_return *
    initial_capital
)

cvar_99_usd <- (
  cvar_99_return *
    initial_capital
)

# ------------------------------------------------------------
# Results table
# ------------------------------------------------------------

monte_carlo_results <- tibble(
  Confidence = c(
    0.95,
    0.99
  ),

  VaR_Return = c(
    var_95_return,
    var_99_return
  ),

  VaR_USD = c(
    var_95_usd,
    var_99_usd
  ),

  CVaR_Return = c(
    cvar_95_return,
    cvar_99_return
  ),

  CVaR_USD = c(
    cvar_95_usd,
    cvar_99_usd
  ),

  Simulations = n_simulations
)

# ------------------------------------------------------------
# Print results
# ------------------------------------------------------------

cat(
  "\n========== R MONTE CARLO RESULTS ==========\n"
)

print(
  monte_carlo_results
)

cat(
  "\n95% Monte Carlo VaR: $",
  format(
    var_95_usd,
    big.mark = ",",
    digits = 2,
    nsmall = 2
  ),
  "\n",
  sep = ""
)

cat(
  "99% Monte Carlo VaR: $",
  format(
    var_99_usd,
    big.mark = ",",
    digits = 2,
    nsmall = 2
  ),
  "\n",
  sep = ""
)

cat(
  "95% Monte Carlo CVaR: $",
  format(
    cvar_95_usd,
    big.mark = ",",
    digits = 2,
    nsmall = 2
  ),
  "\n",
  sep = ""
)

cat(
  "99% Monte Carlo CVaR: $",
  format(
    cvar_99_usd,
    big.mark = ",",
    digits = 2,
    nsmall = 2
  ),
  "\n",
  sep = ""
)

# ------------------------------------------------------------
# Save results
# ------------------------------------------------------------

write_csv(
  monte_carlo_results,
  file.path(
    output_dir,
    "day9_r_monte_carlo_results.csv"
  )
)

# ------------------------------------------------------------
# Save simulated return sample
# ------------------------------------------------------------

simulation_sample <- tibble(
  Simulation = seq_len(
    n_simulations
  ),
  PortfolioReturn =
    simulated_portfolio_returns,
  PortfolioPnL =
    simulated_pnl
)

write_csv(
  simulation_sample,
  file.path(
    output_dir,
    "day9_r_monte_carlo_simulations.csv"
  )
)

# ------------------------------------------------------------
# Finish
# ------------------------------------------------------------

cat(
  "\n========== R MONTE CARLO OUTPUTS ==========\n"
)

cat(
  "outputs/day9/day9_r_monte_carlo_results.csv\n"
)

cat(
  "outputs/day9/day9_r_monte_carlo_simulations.csv\n"
)

cat(
  "===========================================\n"
)
# ============================================================
# DAY 9 - STEP 14
# MONTE CARLO DISTRIBUTION VISUALIZATION
# ============================================================

# ------------------------------------------------------------
# Convert returns to percentage
# ------------------------------------------------------------

simulation_plot_data <- simulation_sample %>%
  mutate(
    PortfolioReturnPct =
      PortfolioReturn * 100
  )

# ------------------------------------------------------------
# Calculate VaR thresholds in percentage terms
# ------------------------------------------------------------

var95_pct <- var_95_return * 100
var99_pct <- var_99_return * 100

# ------------------------------------------------------------
# Monte Carlo distribution plot
# ------------------------------------------------------------

monte_carlo_plot <- ggplot(
  simulation_plot_data,
  aes(
    x = PortfolioReturnPct
  )
) +

  geom_histogram(
    bins = 100
  ) +

  geom_vline(
    xintercept = -var95_pct,
    linetype = "dashed"
  ) +

  geom_vline(
    xintercept = -var99_pct,
    linetype = "dashed"
  ) +

  labs(
    title = "R Monte Carlo Portfolio Return Distribution",
    subtitle = "100,000 correlated five-pair simulations",
    x = "Simulated Portfolio Return (%)",
    y = "Frequency",
    caption = "Dashed lines represent 95% and 99% VaR thresholds"
  ) +

  theme_minimal(
    base_size = 12
  ) +

  theme(
    plot.title = element_text(
      face = "bold"
    )
  )

# ------------------------------------------------------------
# Save figure
# ------------------------------------------------------------

ggsave(
  filename = file.path(
    output_dir,
    "day9_r_monte_carlo_distribution.png"
  ),
  plot = monte_carlo_plot,
  width = 11,
  height = 7,
  dpi = 300
)

cat(
  "\n========== MONTE CARLO PLOT SAVED ==========\n"
)

cat(
  "outputs/day9/day9_r_monte_carlo_distribution.png\n"
)

cat(
  "============================================\n"
)