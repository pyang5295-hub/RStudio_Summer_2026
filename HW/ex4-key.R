#Key: RScript for Exercise 4 (revised)
#Summer 2025, GATech


#1 Metadata (required) and working directory update (optional)
setwd('/Users/YOURNAME/OneDrive/Desktop/GATech/R/R-Summer25')

# Loading libraries
library(tidyverse)
library(broom)
library(readxl)
library(modelsummary)


# =====================================================================
# PART 1: Writing Functions -- 15 points
# =====================================================================

# test vectors
x <- c(1, 2, 3, 4)
y <- c(5, 6, 7, 8)
z <- c(9, NA, 10, 11)

# snippet 1: mean(is.na(x)) -- 5 points
propMissing_fnc <- function(x) {
  mean(is.na(x))
}
identical(mean(is.na(x)), propMissing_fnc(x))
identical(mean(is.na(y)), propMissing_fnc(y))
identical(mean(is.na(z)), propMissing_fnc(z))

# snippet 2: x / sum(x, na.rm = TRUE) -- 5 points
divBySum_fnc <- function(x) {
  x / sum(x, na.rm = TRUE)
}
identical(x / sum(x, na.rm = TRUE), divBySum_fnc(x))
identical(y / sum(y, na.rm = TRUE), divBySum_fnc(y))
identical(z / sum(z, na.rm = TRUE), divBySum_fnc(z))

# snippet 3: round(x / sum(x, na.rm = TRUE) * 100, 1) -- 5 points
pctOfSum_fnc <- function(x) {
  round(x / sum(x, na.rm = TRUE) * 100, 1)
}
identical(round(x / sum(x, na.rm = TRUE) * 100, 1), pctOfSum_fnc(x))
identical(round(y / sum(y, na.rm = TRUE) * 100, 1), pctOfSum_fnc(y))
identical(round(z / sum(z, na.rm = TRUE) * 100, 1), pctOfSum_fnc(z))


# sample variance function -- 5 points
myVar_fnc <- function(x, na.rm = TRUE) {
  mu <- mean(x, na.rm = na.rm)
  obs <- sum(!is.na(x)) - 1
  sum((x - mu)^2, na.rm = na.rm) / obs
}
identical(myVar_fnc(x), var(x))
test_vec <- c(3, 6, 10, 11, 15, 2)
identical(myVar_fnc(test_vec), var(test_vec))
# =====================================================================
# PART 2: Applying Your Functions to Real Data -- 10 points
# =====================================================================

# import flower.xls and convert character columns to factors -- 3 points
flower1 <- read_excel("data/raw/flower.xls")
flower1 <- flower1 |>
  mutate(across(where(is.character), as.factor))
str(flower1)

# verify variance function against var() for weight and shootarea -- 4 points
myVar_fnc(flower1$weight)
var(flower1$weight, na.rm = TRUE)
identical(round(myVar_fnc(flower1$weight), 6), round(var(flower1$weight, na.rm = TRUE), 6))

myVar_fnc(flower1$shootarea)
var(flower1$shootarea, na.rm = TRUE)

# store both results in a list -- 3 points
flower_variances <- list(
  weight = myVar_fnc(flower1$weight),
  shootarea = myVar_fnc(flower1$shootarea)
)
flower_variances[["weight"]]
flower_variances[["shootarea"]]


# =====================================================================
# PART 3: A Function That Fits a Model -- 20 points
# =====================================================================

# fit_flower_model() -- 8 points
fit_flower_model <- function(data, label) {
  model <- lm(shootarea ~ weight, data = data)
  result <- tidy(model)
  result$group <- label
  return(result)
}

fit_flower_model(flower1, label = "All Nitrogen Levels")

# loop across nitrogen levels and collect results -- 8 points
nitrogen_levels <- levels(flower1$nitrogen)
nitrogen_results <- list()

for (n in nitrogen_levels) {
  subset_data <- filter(flower1, nitrogen == n)
  nitrogen_results[[n]] <- fit_flower_model(subset_data, label = n)
}

nitrogen_table <- bind_rows(nitrogen_results)
nitrogen_table

# interpretation -- 4 points
nitrogen_table |> filter(term == "weight")
# The weight coefficient (estimate) does shift somewhat across nitrogen
# levels, suggesting the weight-shootarea relationship may not be
# perfectly uniform across nitrogen treatments -- worth checking
# whether these differences are statistically meaningful before
# drawing strong conclusions (their p.value column, visible in the
# same table, is the natural next thing to check).


# =====================================================================
# PART 4: A Basic Regression -- 20 points
# =====================================================================

model_flower <- lm(shootarea ~ weight + nitrogen, data = flower1)
summary(model_flower)
tidy(model_flower)
glance(model_flower)

# Q1: Is weight statistically significant at 0.05? -- 4 points
# Check the p.value for the weight row in tidy(model_flower) against
# 0.05 -- answer depends on your actual output.

# Q2: which nitrogen level is the reference category? -- 4 points
levels(flower1$nitrogen)
# The FIRST level shown (alphabetically first, by default: "high") is
# the reference category -- it has no separate coefficient of its own;
# it's absorbed into the intercept. The nitrogenlow and nitrogenmedium
# coefficients (if present) represent the difference from "high."

# Q3: what does r.squared tell us? -- 4 points
glance(model_flower)$r.squared
# This is the proportion of variation in shootarea explained by weight
# and nitrogen together, on a 0 (no relationship) to 1 (perfect fit)
# scale.

# present cleanly with modelsummary() -- 8 points
modelsummary(list("Shoot Area Model" = model_flower), stars = TRUE)


# =====================================================================
# BONUS: datasummary_balance() -- up to 5 extra points
# =====================================================================
balance_data <- select(flower1, weight, shootarea, treat)
datasummary_balance(~ treat, data = balance_data)
# Compare the tip vs notip means -- answer depends on your actual output.
