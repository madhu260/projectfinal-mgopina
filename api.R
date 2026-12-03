# Run locally with:
#   library(plumber)
#   pr <- plumb("api.R")
#   pr$run(port = 8000)

library(plumber)
library(readxl)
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
    quantity = as.double(quantity),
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
  set_engine("ranger") |>
  set_mode("regression")

final_model <- workflow() |>
  add_recipe(rf_rec) |>
  add_model(rf_model) |>         # workflow
  fit(superstore)                # fits to entire dataset
# -------------- Default values for the predictors -------------
get_mode <- function(x) names(which.max(table(x)))

default_sales        <- mean(superstore$sales)
default_quantity     <- mean(superstore$quantity)
default_discount     <- mean(superstore$discount)
default_category     <- get_mode(superstore$category)
default_sub_category <- get_mode(superstore$sub_category)
default_segment      <- get_mode(superstore$segment)
default_region       <- get_mode(superstore$region)
default_ship_mode    <- get_mode(superstore$ship_mode)

# ------------------ Endpoint 1: pred --------------------------
#* Predict profit for an order
#* @param sales Sales amount
#* @param quantity Number of units sold
#* @param discount Discount from 0 to 0.8
#* @param category Furniture, Office Supplies, or Technology
#* @param sub_category Product sub-category
#* @param segment Consumer, Corporate, or Home Office
#* @param region Central, East, South, or West
#* @param ship_mode Standard Class, Second Class, First Class, or Same Day
#* @get /pred
function(res,
         sales = default_sales,
         quantity = default_quantity,
         discount = default_discount,
         category = default_category,
         sub_category = default_sub_category,
         segment = default_segment,
         region = default_region,
         ship_mode = default_ship_mode) {
  
  # convert query string text type
  new_data <- tibble(
    sales        = as.numeric(sales),
    quantity     = as.numeric(quantity),
    discount     = as.numeric(discount),
    category     = factor(category, levels = levels(superstore$category)),
    sub_category = factor(sub_category, levels = levels(superstore$sub_category)),
    segment      = factor(segment, levels = levels(superstore$segment)),
    region       = factor(region, levels = levels(superstore$region)),
    ship_mode    = factor(ship_mode, levels = levels(superstore$ship_mode))
  )
  
  if (anyNA(new_data)) {
    res$status <- 400
    return(list(error = "Invalid input"))
  }
  
  pred <- predict(final_model, new_data = new_data)
}

# ------------------ Endpoint 2: info --------------------------
#* Project information
#* @get /info
function() {
  list(
    name = "Madhu Gopinath",
    url = "https://madhu260.github.io/projectfinal-mgopina/"
  )
}

# --------------------- Example API calls ----------------------
# 1. default        2. big discount        3. normal looking with few params
# http://localhost:8000/pred
# http://localhost:8000/pred?sales=100&quantity=2&discount=0.6
# http://localhost:8000/pred?sales=1000&quantity=1&discount=0.1&category=Technology&sub_category=Copiers

