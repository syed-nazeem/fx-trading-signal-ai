# ============================================================
# DAY 9 - STEP 15/16
# R SHINY DASHBOARD PROTOTYPE
# FX TRADING SIGNAL AI
# ============================================================

library(shiny)
library(tidyverse)

# ------------------------------------------------------------
# Resolve project root reliably
# ------------------------------------------------------------

app_directory <- normalizePath(
  getwd(),
  winslash = "/",
  mustWork = TRUE
)

project_root <- dirname(
  app_directory
)

# ------------------------------------------------------------
# Project files
# ------------------------------------------------------------

data_file <- file.path(
  project_root,
  "outputs",
  "day3_signal_dataset.csv"
)

mc_file <- file.path(
  project_root,
  "outputs",
  "day9",
  "day9_r_monte_carlo_results.csv"
)

model_file <- file.path(
  project_root,
  "outputs",
  "day9",
  "day9_r_model_comparison.csv"
)

# ------------------------------------------------------------
# Required-file validation
# ------------------------------------------------------------

required_files <- c(
  data_file,
  mc_file,
  model_file
)

missing_files <- required_files[
  !file.exists(required_files)
]

if (length(missing_files) > 0) {

  stop(
    paste(
      "Missing required file(s):",
      paste(
        missing_files,
        collapse = "\n"
      )
    )
  )
}

# ------------------------------------------------------------
# Load market data
# ------------------------------------------------------------

fx_data <- read_csv(
  data_file,
  show_col_types = FALSE
) %>%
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
# Load Monte Carlo results
# ------------------------------------------------------------

mc_results <- read_csv(
  mc_file,
  show_col_types = FALSE
)

# ------------------------------------------------------------
# Load model comparison
# ------------------------------------------------------------

model_comparison <- read_csv(
  model_file,
  show_col_types = FALSE
)

# ============================================================
# USER INTERFACE
# ============================================================

ui <- fluidPage(

  titlePanel(
    "FX Trading Signal AI - R Dashboard"
  ),

  sidebarLayout(

    sidebarPanel(

      selectInput(
        inputId = "pair",
        label = "Currency Pair:",
        choices = sort(
          unique(
            fx_data$PairName
          )
        ),
        selected = "EUR/USD"
      ),

      sliderInput(
        inputId = "rows",
        label = "Recent observations:",
        min = 100,
        max = 2000,
        value = 500,
        step = 100
      )

    ),

    mainPanel(

      h3(
        "FX Price and Signal Dashboard"
      ),

      plotOutput(
        outputId = "price_plot",
        height = "500px"
      ),

      h3(
        "Monte Carlo Risk"
      ),

      tableOutput(
        outputId = "risk_table"
      ),

      h3(
        "R Model Comparison"
      ),

      tableOutput(
        outputId = "model_table"
      ),

      h3(
        "Latest Signal"
      ),

      verbatimTextOutput(
        outputId = "latest_signal"
      )

    )
  )
)

# ============================================================
# SERVER
# ============================================================

server <- function(
  input,
  output,
  session
) {

  # ----------------------------------------------------------
  # Selected pair data
  # ----------------------------------------------------------

  selected_data <- reactive({

    fx_data %>%
      filter(
        PairName == input$pair
      ) %>%
      arrange(
        DateTime
      ) %>%
      tail(
        input$rows
      )

  })

  # ----------------------------------------------------------
  # Price chart + BUY/SELL markers
  # ----------------------------------------------------------

  output$price_plot <- renderPlot({

    plot_data <- selected_data() %>%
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

    buy_data <- plot_data %>%
      filter(
        SignalType == "BUY"
      )

    sell_data <- plot_data %>%
      filter(
        SignalType == "SELL"
      )

    ggplot(
      plot_data,
      aes(
        x = DateTime,
        y = Close
      )
    ) +

      # Price
      geom_line(
        linewidth = 0.4
      ) +

      # BUY markers
      geom_point(
        data = buy_data,
        shape = 24,
        size = 2
      ) +

      # SELL markers
      geom_point(
        data = sell_data,
        shape = 25,
        size = 2
      ) +

      labs(
        title = paste(
          input$pair,
          "Price with Trading Signals"
        ),
        subtitle = paste(
          "BUY/STRONG_BUY and",
          "SELL/STRONG_SELL markers"
        ),
        x = "Date",
        y = "Close"
      ) +

      theme_minimal(
        base_size = 12
      ) +

      theme(
        plot.title = element_text(
          face = "bold"
        )
      )

  })

  # ----------------------------------------------------------
  # Monte Carlo risk table
  # ----------------------------------------------------------

  output$risk_table <- renderTable({

    mc_results %>%
      select(
        Confidence,
        VaR_USD,
        CVaR_USD,
        Simulations
      )

  })

  # ----------------------------------------------------------
  # Model comparison table
  # ----------------------------------------------------------

  output$model_table <- renderTable({

    model_comparison

  })

  # ----------------------------------------------------------
  # Latest signal
  # ----------------------------------------------------------

  output$latest_signal <- renderText({

    latest <- selected_data() %>%
      filter(
        !is.na(
          CompositeSignal
        )
      ) %>%
      slice_tail(
        n = 1
      )

    if (
      nrow(latest) == 0
    ) {

      return(
        "No signal available."
      )

    }

    paste0(
      "Pair: ",
      latest$PairName,
      "\n",
      "Time: ",
      latest$DateTime,
      "\n",
      "Close: ",
      latest$Close,
      "\n",
      "Composite Signal: ",
      latest$CompositeSignal,
      "\n",
      "Signal Direction: ",
      latest$SignalDirection
    )

  })

}

# ============================================================
# LAUNCH SHINY APP
# ============================================================

shinyApp(
  ui = ui,
  server = server
)