# Notes-7
# Ping Yang
# Date: 7/20/2026
# Advanced Objects and Functions: Lists, Writing Your Own Functions, Loops
# ECON 4001/6011 -- R Coding, Summer 2026
# Data: Batting.csv, Master.csv


library(tidyverse)
library(broom)     # new today -- turns model output into a tidy data frame


# =====================================================================
# 0. AGENDA
# =====================================================================
# Today: a new data structure (lists), a quick look at tools for BIG
# data, writing your own functions, and two kinds of loops. By the end
# of today we'll have built a tool that automatically fits a model
# across many subsets of data and collects the results into one table
# -- next lecture, we'll learn to properly read and present exactly
# that table.


# =====================================================================
# 1. LISTS: mixing data types together
# =====================================================================
# Recall: vectors and matrices must hold ONE data type (all numeric,
# all character, etc). 
vector1 <- c(2, 4, 6, 8)
vector1
class(vector1) 

vector2 <- c(2, 3, "a", "b")
class(vector2)

matrix1 <- matrix(1:16, nrow = 4)
matrix1
class(matrix1)  # return the genetic classification of the object
typeof(matrix1) # determine the R internal type of storage mode of any object


matrix2 <- matrix(c("Atlanta", "Boston", "Chicago", "Denver",
                  "hot", "cold", "windy", "mild"), nrow = 4)
matrix2
typeof(matrix2)

mixed <- matrix(c("Atlanta", 42, "Boston", 17), nrow = 2)
mixed
class(mixed)
typeof(mixed)

#Lists: One-dimensional objects that can hold combinations of different data types
# A list has no such restriction -- it can hold
# numbers, strings, vectors, data frames, even other lists, all at once.
player_info <- list(
  name = "Hank Aaron",
  active_years = 1954:1976,
  rookie_team = "Milwaukee Braves",
  made_hallOfFame = TRUE
)
player_info
class(player_info)
View(player_info)


df <- data.frame(x = 1:3, y = c("a", "b", "c"))
view(df)
typeof(df)
class(df)

# Could you build a vector with these same 4 pieces of information the
# way we built vectors in Notes-2? Why or why not?


# accessing elements: single brackets [ ] vs double brackets [[ ]]
player_info[1]      # returns a LIST containing the first element and its value
player_info[[1]]    # returns the actual VALUE of the first element
player_info$name    # the $ operator also pulls the actual value, by name


# class(player_info[1]) vs class(player_info[[1]]) -- predict before running.
class(player_info[1])
class(player_info[[1]])



# =====================================================================
# 2. A QUICK LOOK AT BIG DATA TOOLS
# =====================================================================
# For very large datasets, data frames can be slow and memory-heavy.
# data.table: Extremely fast, multi-threaded package for data manipulation.
# dtplyr: Provides the speed of data.table while letting you write familiar, clean dplyr syntax.
# fread(), from the data.table package, is a much faster alternative to
# read.csv() / read_csv() for large files:
library(data.table)
batting_dt <- fread("data/raw/Batting.csv")
class(batting_dt)

# batting_dt is class "data.table". dtplyr package bridges data.table
# objects back into the dplyr syntax we already know. 
# dtplyr -- it translates ordinary dplyr code to run on a
# data.table behind the scenes, so you get speed without new syntax.

# as.data.frame() can coerce any R object - such as a data table - into a data frame.
batting_df <- as.data.frame(batting_dt)
class(batting_df)
rm(batting_dt, batting_df)

# A tibble is a data object that is specific to the tidyverse. 
# It is the equivalent to a data frame in Base R. 
# The tibble( ) syntax will create a data frame of the class tbl_df and 
# is considered to be “lazier” in terms of manipulating output.
#For example: a data frame automatically converted strings to factors,
# A tibble never does.

df <- data.frame(weight = c(150, 160))
df$wei   

tbl <- tibble(weight = c(150, 160))
tbl$wei

# =====================================================================
# 3. WRITING YOUR OWN FUNCTIONS
# =====================================================================
# "Functions are robots, not AI. They cannot make decisions on their
# own -- they do exactly as they're told, no more and no less."
# Construct one with: name <- function(argument1, argument2...) { expression }
# where the expression is any R commands.
city <- data.frame(
  bologna = rnorm(100),
  dakar = rnorm(100),
  marseille = c(rep(NA, 10), rnorm(90)),
  seoul = rnorm(100)
)
view(city)

multiply_cities <- function(x, y) {
  result <- x * y
  return(result)
}
# multiply_cities <- function(x, y) {
#  return(x * y)
# }


# To use a function, type name(argument1, argument2,...)
bologna_dakar_fnc <- multiply_cities(x = city$bologna, y = city$dakar)
bologna_dakar_fnc


# Apply multiply_cities() to marseille (which has 10 NAs) and seoul.
# Predict: how many NA values will the result have, and why?
marseille_seoul_fnc <- multiply_cities(x = city$marseille, y = city$seoul)
sum(is.na(marseille_seoul_fnc))


# add a warning so the function tells us when it produces NAs with warning(),
# and run the multiplication again
multiply_cities <- function(x, y) {
  result <- x * y
  if(any(is.na(result))){
    warning("The function has produced NAs")
  }
  return(result)
}

marseille_seoul_fnc <- multiply_cities(x = city$marseille, y = city$seoul)


# --- Now let's generalize something you already seen: lm() -----------
# Linear regression models are run using the lm()
# lm() is a function too -- one that already exists in Base R. Its
# inputs are a formula (y ~ x + z) and a data frame; its output is a fitted
# model object. We'll unpack what that output MEANS next lecture --
# today, treat it like any other function you're calling: give it
# inputs, get an output.

players <- read_csv("data/raw/Master.csv")
batting <- read_csv("data/raw/Batting.csv", na = "")

merged <- batting |>
  filter(AB > 100) |>
  left_join(players, by = "playerID")
view(merged)
model <- lm(HR ~ weight + height, data = merged)
model
# summary() displays the regression output
summary(model)

# broom::tidy() turns that model's output into an ordinary data frame
# -- something you can pipe, filter, and stack, exactly like any
# tibble you've worked with all semester.
tidy(model)

# Compare printing model directly versus tidy(model).
# What's different about the OBJECT TYPE of what you get back?
class(model)
class(tidy(model))


# --- Generalize this into our OWN function ------------------------------
# We're going to write a function that fits this same model on any
# subset of data we hand it, and labels the result -- so we can reuse
# it across many different groups without retyping lm() every time.
fit_hr_model <- function(data, label) {
  model <- lm(HR ~ weight + height, data = data)
  result <- tidy(model)
  result$group <- label
  return(result)
}

fit_hr_model(merged, label = "All Years")


# Use fit_hr_model() to fit the same model on only National League
# (lgID == "NL") players.
# Hint: filter()
fit_hr_model(filter(merged, lgID == "NL") , label = "National League")




# =====================================================================
# 4. FOR LOOPS: fitting our function across many decades
# =====================================================================
# Used to repeat a task a KNOWN, defined number of times over a discrete 
# set of values. let's loop fit_hr_model() over
# every decade of baseball history and collect the results.

merged <- merged |>
  mutate(decade = floor(yearID / 10) * 10)

decades <- sort(unique(merged$decade))
decades


# We're about to loop over every value in `decades`. Before running,
# predict roughly how many times this loop will run, based on what you
# just printed.
length(decades)

results <- list()   # an empty list to collect each decade's results

for (d in decades) {
  subset_data <- filter(merged, decade == d)
  results[[as.character(d)]] <- fit_hr_model(subset_data, label = d)
}
view(results)

# look at just the 1990s result
results[["1990"]]


# stack every decade's results into ONE combined table
all_decades <- bind_rows(results)
all_decades


# Look at the `estimate` column for the weight coefficient across
# decades. Without worrying about statistical significance yet (that's
# next lecture), does the relationship between weight and HR look
# roughly STABLE across decades, or does it swing around a lot?
library(ggplot2)
weight_trend <- all_decades |>
  filter(term == "weight")
weight_estimation <- ggplot(data = weight_trend, mapping = aes(x = group, y = estimate)) + 
  geom_point() +
  geom_line() +
  xlab("Decade") +
  ylab("Weight Coefficient") +
  ggtitle("Weight Coefficient Change Over Time") +
  theme_light()
weight_estimation

# =====================================================================
# 5. WHILE LOOPS
# =====================================================================
# Used to repeat a task until a logical condition is met -- the number
# of repeats does NOT need to be known in advance.
# while(logicalCondition){expression}
i <- 0

while (i <= 4) {
  i <- i + 1
  print(i)
}


# What would happen if the line i <- i + 1 were accidentally left out?
# Don't run it -- just predict.


# =====================================================================
# 6. A SAFE HELPER FUNCTION: handling division edge cases
# =====================================================================
# Recall: dividing by zero in R doesn't error -- it silently returns
# Inf or NaN, which can quietly corrupt later analysis.
5 / 0     # Inf, not an error
0 / 0     # NaN (Not a Number), not an error

safe_avg <- function(H, AB) {
  result <- H / AB
  result <- ifelse(is.nan(result) | is.infinite(result), NA, result)
  return(result)
}

merged <- merged |>
  mutate(avg_safe = safe_avg(H, AB))


# Why might it matter for a regression -- like the ones we just fit --
# whether Inf/NaN values are cleaned before modeling rather than after?



