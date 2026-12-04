# ST558 Final Project 

## Overview

The goal of this project is to predict profit levels of a superstore based on various predictors (`sales`, `quantity`, `discount`, `category`, `sub_category`, `segment`, `region`, `ship_mode`).
A random forest and a regression tree are fitted on this dataset, the best models from both types are compared on a test set and the "winner" is fitted on the full dataset then made available through an API.

## Data

The data come from the [Superstore dataset on Kaggle](https://www.kaggle.com/datasets/juhi1994/superstore/data). 
The dataset contains 9,994 observations and 21 columns, where each row is one product on one order, with information about the customer, location, product, and sale (sales, quantity, discount, profit) and shipping.

Pre-processing included subsetting to the response variable and relevant predictors, cleaning the names, and checking for missingness.

## Modeling
The data are split into a 70% training set and a 30% test set, and both models are tuned using 5-fold cross-validation through the `tidymodels` framework.

- **Regression Tree**: Tuned using `tree_depth` and `cost_complexity`, with `min_n` fixed at 20.
- **Random Forest**: Fitted using 500 trees and tuned over all possible values of `mtry` after dummy encoding.

Models are compared on the test set using RMSE, but $R^2$ is also provided for context.

| Model           | RMSE   | R²    |
|-----------------|--------|-------|
| Regression Tree | 191.30 | 0.512 |
| Random Forest   | 129.66 | 0.831 |

Random forest was the final winning model based on its lower RMSE and refitted to the entire dataset using 500 trees and `mtry` = 21.
The process is documented and explained in [this vignette](https://madhu260.github.io/projectfinal-mgopina/) 

## API 

The final random forest model is available through a Plumber API with two endpoints:

- **/pred**: Predicts profit based on the eight predictors, using the mean for numeric variables and the most frequent class for categorical variables as default values.
- **/info**: Returns the author's name and the rendered GitHub Pages URL.

This can be run using:

```
docker build -t store_api .
docker run --rm -p 8000:8000 store_api
```

Access the prediction endpoint using the given format. All the parameters are optional, and have default values.

```
http://localhost:8000/pred?sales=<value>&quantity=<value>&discount=<value>&category=<value>&sub_category=<value>&segment=<value>&region=<value>&ship_mode=<value>
```

Example given below. More provided in [`api.R`](api.R).
```
http://localhost:8000/pred?sales=900&quantity=3&discount=0&category=Technology&sub_category=Copiers&segment=Corporate&region=West&ship_mode=First%20Class
```

Valid categorical values: 
- `category`: Furniture, Office Supplies, Technology
- `segment`: Consumer, Corporate, Home Office
- `region`: Central, East, South, West
- `ship_mode`: Standard Class, Second Class, First Class, Same Day

## Project Deliverables

- Vignette: https://madhu260.github.io/projectfinal-mgopina/
- Docker Image: https://drive.google.com/file/d/1hAXrOGO3sMLJxYLq-5L8v4g2_hqeLWO9/view?usp=sharing
- Video Demonstration: https://ncsu.zoom.us/rec/share/nDNxjRGfp6dzZs98KCrtFKeY1DdG0QKlNv5f36N8pBdDItNAYB7EfdHqi-mQh4-L.pRYTpi87ENDzWgQj


## Files

```text
projectfinal-mgopina/
├── data/
│   └── us_superstore.xls     # Superstore data 
├── docs/
│   ├── index_files/
│   ├── .nojekyll
│   └── index.html            # vignette
├── .gitignore
├── .nojekyll
├── .dockerignore
├── Dockerfile
├── LICENSE
├── README.md
├── _quarto.yml
├── api.R                     # plumber API (/pred and /info endpoints)
├── index.qmd                 # modeling vignette source
└── projectfinal-mgopina.Rproj
```