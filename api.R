# Run locally with:
#   library(plumber)
#   pr <- plumb("api.R")
#   pr$run(port = 8000)

library(plumber)
library(readr)
library(dplyr)
library(janitor)
library(recipes)
library(parsnip)
library(workflows)
library(tibble)

set.seed(123)                  # reproducibility

# --------------------- Data/Preprocess --------------------------
superstore <- read_excel("data/us_superstore.xls") |>
  clean_names() |>
  mutate(
    profit = as.double(profit),
    sales = as.double(sales),
    quantity = as.integer(quantity),
    discount = as.double(discount),
    category = factor(category),
    sub_category = factor(sub_category),
    ship_mode = factor(ship_mode),
    segment = factor(segment),
    region = factor(region)
  ) |>
  select(profit, sales, quantity, discount, category,
         sub_category, ship_mode, segment, region)

# ---------------- Recipe + Fit Best Model (RF) -----------------
rf_rec <- recipe(profit ~ ., data = superstore) |>
  step_dummy(all_nominal_predictors())

rf_model <- rand_forest(mtry = 21, trees = 500) |>
  set_engine("ranger", importance = "impurity") |>
  set_mode("regression")

final_model <- workflow() |>
  add_recipe(rf_rec) |>
  add_model(rf_model) |>         # workflow
  fit(superstore)                # fits to entire dataset
