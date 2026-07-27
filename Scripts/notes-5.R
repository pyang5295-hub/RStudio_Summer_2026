# Lecture Notes 5
# Ping Yang
# Date: 7/13/2026
# The tidyverse, Part I: Packages, Importing Data, and dplyr Verbs
# ECON 4001/6011 -- R Coding, Summer 2025
# Data: Lahman Baseball Database (Master.csv, Batting.csv), flower.txt



# =====================================================================
# 0. AGENDA
# =====================================================================
# Today we cover 3 things:
#   1) What packages and libraries are, and why the tidyverse is special
#   2) Importing data the "tidyverse way" with the readr package
#   3) The first 6 dplyr verbs for reshaping a single data frame
# We'll close with a research-style question using the batting data.


# =====================================================================
# 1. PACKAGES & LIBRARIES
# =====================================================================

# A package is a bundle of functions, data, and help files that adds
# functionality to R. Packages let other people extend what R can do --
# clean data, make visualizations, connect to APIs, even post to social
# media -- without you having to write that code yourself.

# "Base R" refers to everything R can do right out of the box, with NO
# packages loaded. Base R already includes functions like mean(), lm(),
# read.csv(), and plot() -- we've been using Base R all along.



# Installing a package is a ONE-TIME action per computer -- like
# installing an app on your phone. Loading a package with library() is
# something you do EVERY session you want to use it -- like opening
# an app you've already installed.

# install.packages("tidyverse")     # run this once, then comment it out
library(tidyverse)

# Suppose you restart RStudio tomorrow and immediately try to run
# filter(batting, yearID == 2015) without calling library(tidyverse)
# first. What error message would you expect to see?
# ANSWER: something like "could not find function 'filter'" -- R can
# see the function only after the relevant library is loaded.


# The tidyverse isn't really one package -- it's a collection of 9 "core"
# packages that are designed to work together and share a common grammar:
# dplyr, forcats, ggplot2, lubridate, purrr, readr, stringr, tibble, tidyr.
# Loading library(tidyverse) loads all 9 (plus a few extras) at once.

library(dplyr)     # data wrangling verbs
library(readr)     # fast, consistent data import
library(ggplot2)   # visualization (next lecture!)

# When you load tidyverse, R prints a "Conflicts" message in red. This
# means some tidyverse function is masking (overwriting) a Base R
# function of the same name. If you ever need the Base R version after
# loading dplyr, call it by its full name: package::function().
# Example: stats::filter() vs dplyr::filter()


# =====================================================================
# 2. IMPORTING DATA WITH readr
# =====================================================================

# readr is the tidyverse's import package. Its two workhorse functions:
#   read_csv()   -- comma-separated values, returns a tibble
# Assume the first row of the data contains the variable names by default (header = TRUE)
# A tibble is the tidyverse's version of a data frame
#   read_delim() -- general delimited files (tabs, semicolons, etc.)
# Assumes data are seperated by semicolons and that a comma is used instead of a decimal point.
# Any character can be used as a delimiter, but the comma, tab, and colon  are the most widely used.
# Compare these to the Base R functions we've already used:
#   read.csv()   -- comma-separated, returns a data frame
#   read.delim() -- tab-separated, returns a data frame

# Notice the naming difference: readr functions use an UNDERSCORE
# (read_csv), Base R functions use a PERIOD (read.csv). Easy to mix up!

# --- Base R import, for comparison ---------------------------------------
players_base <- read.csv("data/raw/Master.csv", stringsAsFactors = FALSE)
class(players_base)

# --- readr import -----------------------------------------------------
players_tidy <- read_csv("data/raw/Master.csv")
class(players_tidy)

# returns a TIBBLE, which behaves like a data frame but prints more
# compactly and never silently converts strings to factors.

# stringsAsFactors, revisited --------------------------------------------
# Factors are data structures that present categorical data.
#  A default argument is stringsAsFactors = TRUE

# Recall: in Base R, read.csv() used to default to stringsAsFactors=TRUE
# (R versions before 4.0). readr's read_csv() NEVER converts strings to
# factors, no matter your R version -- character columns stay character.


# Import the Batting.csv file using the readr equivalent of read.csv().
batting_tidy <- read_csv("data/raw/Batting.csv")
head(batting_tidy)


# Recall from Notes-3: the lgID column contains the literal string "NA",
# which stands for the National Association (1871-1875) -- a real league,
# not a missing value! read.csv() needed na.strings="" to protect it.
# readr's read_csv() has the SAME default behavior: by default it treats
# both "" and the string "NA" as missing (na = c("", "NA")).

unique(batting_tidy$lgID)


# The readr fix uses the na= argument (the readr equivalent of
# na.strings=) to say "only treat blank cells as missing":
batting_fixed <- read_csv("data/raw/Batting.csv", na = "")
unique(batting_fixed$lgID)
# Better -- "NA" (National Association) survives as a real category.


# read_delim() for other delimiters ----------------------------------------
# flower.txt is tab-delimited. Compare the Base R and readr approaches:
flower_base <- read.delim("data/raw/flower.txt", stringsAsFactors = TRUE)
str(flower_base)

flower_tidy <- read_delim("data/raw/flower.txt", delim = "\t")
str(flower_tidy)

# read_delim() requires you to specify delim= explicitly (readr won't
# guess). If you forget the delim argument entirely, or set delim=","
# on a tab-separated file,  everything gets crammed into a single column, 
# because R is looking for commas that don't exist in the file.


# Tidy Data, defined --------------------------------------------------------
# "Tidy" data follows 3 rules:
#   1. Every variable has its own column
#   2. Every observation has its own row
#   3. Every value has its own cell
# Missing values are represented by NA (with the caveats we just saw!).
# Keep column names concise, with no spaces or special characters.
# Both Master.csv and Batting.csv are already tidy -- that's why we can
# import and immediately start analyzing them.


# =====================================================================
# 3. dplyr VERBS: RESHAPING A SINGLE TABLE
# =====================================================================

# dplyr verbs share a common structure:
#   - first argument is always a data frame (or tibble)
#   - later arguments reference columns WITHOUT quotation marks 
#   - the output is always a new data frame

# We'll build intuition using storms (a dataset built into dplyr, so no
# import needed), then translate each verb to our baseball data.

data()             # see the full catalog of built-in datasets
View(storms)
str(storms)



# ---- filter(): keep ROWS that meet a condition ---------------------------

# the Base R way
storms[storms$year >= 1980 & storms$wind >= 50 & (storms$month == 8 | storms$month == 9), 1:10]

# the dplyr way
filter(storms, year >= 1980, wind >= 50, month == 8 | month == 9)[, 1:10]

# Every comma-separated condition must be TRUE for a row to be kept.

# Use filter() on batting_fixed to keep only rows where AB > 300 and
# yearID >= 2000.
# ??? Your code here
filter(batting_fixed, AB >300 , yearID >= 2000)


# ---- arrange(): SORT rows ---------------------------------------------

# the Base R way
head(storms[order(-storms$lat, -storms$long, storms$name, storms$month, storms$status), 1:10])

# the dplyr way
head(arrange(storms, desc(lat), desc(long), name, month, status))[, 1:10]

# Sort batting_fixed by HR, descending, then by yearID ascending
# ??? Your code here
arrange(batting_fixed, desc(HR), yearID)

# ---- select(): keep specific COLUMNS -----------------------------------

# the Base R way
head(storms[, c("year", "day", "name", "status")])

# the dplyr way -- no quotation marks needed
head(select(storms, year, month, day, name, status))

# What do you predict select(storms, -name) will do, given what the
# minus sign (-) meant with which() back in Notes-4?
select(storms, -name)


# Use select() to keep only playerID, yearID, teamID, and HR from
# batting_fixed.
# ??? Your code here
select(batting_fixed, playerID, yearID, teamID, HR)


# ---- mutate(): create or modify COLUMNS ----------------------------------

# the Base R way
storms$avgWind = mean(storms$wind)
storms$minPressure = min(storms$pressure)
head(storms[ , c("name", "year", "avgWind", "minPressure")])

# the dplyr way
mutate(storms,
       avgWind = mean(wind),
       minPressure = min(pressure))
tail(select(storms, year, month, day, name, avgWind, minPressure, status))

# Create a batting average column called avg using mutate()
# instead of the base R $ syntax from Notes-3 (batting$avg <- H/AB)
# ??? Your code here
batting_fixed <- mutate(batting_fixed, 
       avg = H/AB)
head(select(batting_fixed, playerID, teamID, lgID, avg))

# ---- rename(): rename COLUMNS --------------------------------------------

# the Base R way
names(storms)
names(storms)[which(names(storms) == "lat")] = "lattitude"

# the dplyr way -- new name goes on the LEFT of the equal sign
storms = rename(storms, longitude = long)
names(storms)

# Compare this to mutate() -- is the pattern the same?


# ---- group_by(): set up data for group-wise summaries ---------------------
# summarizing with dplyr -- find the windiest storms of 2005
windy = filter(storms, year == 2005)
windy = group_by(windy, name)
windy = arrange(windy, desc(wind))
windy = mutate(windy, rank = rank(desc(wind), ties.method = "min")) 
# rank() takes a vector and returns each element's rank position
# ties.method = "min" controls what happens when two storms have the exact same wind speed.
windy[1:20, c("name", "status", "wind")]


# group_by() alone doesn't change how the data LOOKS when printed.
# It invisibly tags the data frame so that later verbs (like
# mutate() or summarize()) are computed SEPARATELY within each group,
# rather than across the whole table.


# =====================================================================
# 4. PIPING: chaining verbs together
# =====================================================================

# The pipe |> means "then." 
# You'll see two versions of the pipe in the wild:
#   |>   the native R pipe (built into R since version 4.1, no package needed)
#   %>%  the magrittr/tidyverse pipe (older, still everywhere in tutorials
#        and Stack Overflow, requires magrittr or tidyverse to be loaded)
# They do the same job for everything we're doing today. We'll use |>
# since it works with zero packages loaded, but don't be thrown off if
# you see %>% in an outside resource -- read it the same way.

storms |>
  filter(year >= 1980, wind >= 50, month == 8 | month == 9) |>
  group_by(year, month, day, name, status) |>
  summarize(
    avgWind = mean(wind, na.rm = TRUE),
    minPressure = min(pressure)
  )

# Start with batting_fixed, then keep only rows from 1990 or later, 
# then group by yearID, then find the average HR per row in each year.
batting_fixed |>
  filter(yearID >= 1990) |>
  group_by(yearID) |>
  summarize(avgHR = mean(HR, na.rm = TRUE))

# =====================================================================
# 5. YOUR TURN: Independent Practice
# =====================================================================
#
# TASK: Using ONE pipe chain on batting_fixed, find the average batting
# average (H / AB) by decade, for players with more than 400 at-bats
# in a season.
#
# Steps you'll need, in order:
#   1. filter() to keep only rows where AB > 400
#   2. mutate() to create a decade column (hint: floor(yearID / 10) * 10
#      rounds any year down to its decade -- e.g., 1987 becomes 1980)
#   3. mutate() again (or in the same call) to create a batting average
#      column: H / AB
#   4. group_by() the decade column
#   5. summarize() the average of your batting average column
#
# Note: you may need floor() to round a number down to the nearest whole number\

# Write your pipe chain below this line. Take your best shot before
# looking at the answer.
# ??? Your code here
batting_fixed |>
  filter(AB >= 400) |>
  mutate(decade = floor(yearID / 10) * 10,
         avg = H/AB) |>
  group_by(decade) |>
  summarise(avgBA = mean(avg, na.rm = TRUE))
  
  




# =====================================================================
# 6. RESEARCH EXAMPLE: Did home run production change after 1961?
# =====================================================================
# Recall from Notes-3: MLB expanded from 16 to 20 teams in 1961, adding
# new roster spots and (some argue) diluting pitching talent. We already
# created an `era` variable (Pre Expansion / Expansion) with ifelse().
# Let's use our new dplyr + pipe skills to test whether home run rates
# actually differ by era -- a simple structural-break style question,
# the same logic economists use to test whether a policy change shifted
# an outcome.

# recreate the era variable on our readr-imported, NA-safe data
batting_fixed <- batting_fixed |>
  mutate(era = ifelse(yearID < 1961, "Pre Expansion", "Expansion"))

# Before running this, predict: will the Expansion era's average HR per
# player-season be higher, lower, or about the same as the Pre
# Expansion era? What's your economic intuition -- more teams means
# more roster spots for marginal players, but also more games and
# possibly diluted pitching. Which effect do you think dominates?

era_summary <- batting_fixed |>
  filter(!is.na(AB), AB > 0) |>
  group_by(era) |>
  summarize(
    avgHR_per_season = mean(HR, na.rm = TRUE),
    avgHRrate = mean(HR / AB, na.rm = TRUE),
    n_playerSeasons = n()
  )
era_summary


# a quick visual preview (we'll build proper ggplot2 graphics next lecture)
yearly_rate <- batting_fixed |>
  filter(!is.na(AB), AB > 0) |>
  group_by(yearID) |>
  summarize(avgHRrate = mean(HR / AB, na.rm = TRUE))

plot(yearly_rate$yearID, yearly_rate$avgHRrate,
     type = "l",
     xlab = "Year",
     ylab = "Average HR per At-Bat",
     main = "League-Wide Home Run Rate Over Time")
abline(v = 1961, col = "red", lty = 2)

# Look at the plot. Does the red dashed line (1961) line up with an
# obvious jump in the trend, or does the HR rate look like it was
# already climbing before expansion? What does that suggest about
# attributing the change to the 1961 expansion alone versus other
# confounding factors (steroid era, ballpark dimensions, etc.)?

