# Notes-8
# Ping Yang
# Date: 7/22/2026
# Basic Statistics: Reading and Presenting Linear Regression
# ECON 4001/6011 -- R Coding, Summer 2026
# Data: Master.csv, Batting.csv



library(tidyverse)
library(broom)          # tidy() -- from last lecture
library(modelsummary)   # new today -- clean, presentable regression tables


# =====================================================================
# 0. AGENDA + RECAP
# =====================================================================
# Last time, we wrote fit_hr_model() -- a function wrapping lm() and
# broom::tidy() -- and looped it across every decade of baseball
# history, stacking the results into all_decades. We looked at the raw
# coefficients but didn't yet know whether any of them meant anything.
# Today: how to actually READ a regression, add more predictors, use
# categorical variables, and present results properly.


# =====================================================================
# 1. REBUILD OUR DATA
# =====================================================================
players <- read_csv("data/raw/Master.csv")
batting <- read_csv("data/raw/Batting.csv", na = "")

merged <- batting |>
  filter(AB > 100) |>
  left_join(players, by = "playerID") |>
  mutate(avg = ifelse(AB > 0, H / AB, NA),
         bats = as.factor(bats))
table(merged$bats)

# =====================================================================
# 2. READING A SINGLE MODEL PROPERLY
# =====================================================================
model1 <- lm(HR ~ weight, data = merged)
model1
summary(model1)
# HR = -24.8077 + 0.1749 * weight
tidy(model1)
# Last lecture we only looked at tidy(model1)'s "estimate" column. Run
# it again now and look at the OTHER columns. Which column tells you
# whether weight is a statistically meaningful predictor, not just a
# nonzero number?
tidy(model1)

# glance() gives you the MODEL-level statistics (one row), instead of
# one row per coefficient
glance(model1)




# =====================================================================
# 3. MULTIPLE REGRESSION: adding more predictors (12 min)
# =====================================================================
# Add predictors with a plus sign. Each coefficient is now interpreted
# "holding the other variables constant."
model2 <- lm(HR ~ weight + height, data = merged)
model3 <- lm(HR ~ weight + height + AB, data = merged)

tidy(model2)


# Compare the weight coefficient in tidy(model1) versus tidy(model2).
# Does it stay exactly the same after adding height? What does that
# tell you about weight and height's relationship with EACH OTHER?



# FILL IN THE BLANK 1 -----------------------------------------------------
# Fit a model predicting batting average (avg) from height and weight.
# How would you explain the results? Do you know the full model?
model4 <- lm(avg ~ weight + height, data = merged)
tidy(model4)

# =====================================================================
# 4. CATEGORICAL PREDICTORS
# =====================================================================
# lm() handles factor predictors automatically -- creating "dummy"
# (0/1) variables behind the scenes, one per category minus a baseline.
model5 <- lm(HR ~ weight + bats, data = merged)
tidy(model5)


# bats has 3 levels (Left, Right, Both), but you won't see 3
# coefficients for it. Why does one category disappear from the table?



# =====================================================================
# 5. THE PAYOFF: modelsummary()
# =====================================================================
# Instead of five separate summary() printouts, put every model
# side-by-side in ONE clean table.
modelsummary(list(
  "Weight Only" = model1,
  "+ Height" = model2,
  "+ AB" = model3,
  "+ Bats" = model5
), stars = TRUE)


# Scan across a row of coefficients in the table you just built. Does
# the weight coefficient stay fairly stable across all four models, or
# does it change a lot as more predictors get added? What would a
# STABLE coefficient suggest about how confident you can be in it?



# --- Now revisit last lecture's decade-by-decade loop -------------------
# Recall all_decades from Notes-7 -- let's rebuild it here, then present
# it properly instead of as a raw stacked table.
fit_hr_model <- function(data, label) {
  model <- lm(HR ~ weight, data = data)
  result <- tidy(model)
  result$group <- label
  return(result)
}

merged <- merged |> mutate(decade = floor(yearID / 10) * 10)
decades <- sort(unique(merged$decade))

decade_models <- list()
for (d in decades) {
  decade_models[[as.character(d)]] <- lm(HR ~ weight, data = filter(merged, decade == d))
}

# modelsummary() can take a whole LIST of models directly -- no loop
# needed to build the table itself, just to fit the models
modelsummary(decade_models[c("1960", "1970", "1980", "1990", "2000")], stars = TRUE)




# =====================================================================
# 6. PREDICTION
# =====================================================================
new_player <- data.frame(weight = 210, height = 74, AB = 500)
predict(model3, newdata = new_player)


# =====================================================================
# 7. RESEARCH EXAMPLE: Did the AL's Designated Hitter rule change
#    batting stats?
# =====================================================================
# In 1973, the American League adopted the Designated Hitter (DH) rule:
# a DH bats in place of the pitcher, who is traditionally one of the
# weakest hitters on any team. The National League did NOT adopt the DH
# until 2022. That gives us a nearly 50-year window (1973-2021) where
# two leagues played in the SAME seasons, under the same era-wide
# conditions (same equipment, same training advances, same expansion
# history) -- with one clear rule difference between them. That's a
# much cleaner comparison than stretching across a century of history,
# because both groups share the same time period.

dh_era <- merged |>
  filter(yearID >= 1973, yearID <= 2021, lgID %in% c("AL", "NL"))


# Before looking at any numbers: pitchers are included in Batting.csv
# and are traditionally very weak hitters. In the NL during this
# window, pitchers still batted. In the AL, a DH batted in their place
# instead. Predict: do you expect AL's average batting stats (HR, avg)
# to be HIGHER, LOWER, or about the same as NL's, and why?

# --- Check the two groups with a balance table ---------------------------
# datasummary_balance() compares summary statistics of several
# variables ACROSS groups, side by side, in one table -- and with
# exactly two groups, it also runs a difference-in-means test for you.
balance_data <- select(dh_era, HR, weight, height, AB, avg, lgID)
datasummary_balance(~ lgID, data = balance_data)


# Look at the HR and avg rows. Does the direction of the difference
# match your Checkpoint 9 prediction? Is the difference in means
# flagged as statistically significant?

# --- Now check whether the weight-HR relationship itself differs -------
model_AL <- lm(HR ~ weight, data = filter(dh_era, lgID == "AL"))
model_NL <- lm(HR ~ weight, data = filter(dh_era, lgID == "NL"))

modelsummary(list("AL (has DH)" = model_AL, "NL (no DH)" = model_NL), stars = TRUE)


