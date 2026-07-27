# Lecture Notes 4
# Ping Yang
# Date: 7/8/2026
# R Coding Summer 2026, GA Tech

# Topics: Importing Data · Exploring · Cleaning · Filtering · Sorting
#         Creating Variables · Base R Visualization
#
# Datasets: Master.csv (players) · Batting.csv (batting stats)

# F. Importing & First Look at Data ────────────────────────────────────────────

# Download the data file from canvas, and put it under your program file as raw data
# Import a csv. file after downloading the readr package
library(readr)
players <- read.csv("data/raw/Master.csv")
batting  <- read.csv("data/raw/Batting.csv",
                     stringsAsFactors = FALSE,
                     na.strings = "") 
# NA is 'National Association', is not missing, and should be a string
# Use na.string = "" to protect "NA" from being misread as a missing value

# ── First look functions ──────────────────────────────────────────────────────

# View() opens the full spreadsheet - good for a quick visual check
View(players)

# head() and tail() - first/last N rows (default 6, can change)
head(players)
head(players, 3)
head(batting, 3)
players[1:3, ]

# str() - structure: column names, types, and a preview of values
str(players)

# names() - all column names
names(players)
names(batting)

# How many players are in the dataset? How many variables?
nrow(players)
ncol(players)

# What data type is the "debut" column?
class(players$debut)

# grepl() - find columns whose names match a pattern (pattern matching and replacement)
# Very useful when you have many columns and can't remember exact names
names(players)[grepl("birth", names(players))] # all birth-related columns
names(players)[grepl("name", names(players))]  # all name-related columns

# str() on a subset of columns
# examine the structure of all rows and only columns with "birth" in the name 
str(players[, grepl("birth", names(players))])

# unique() - see all distinct values in a column
unique(players$birthCountry)    # how many countries?
length(unique(players$birthCountry))   # count them

# which.max() / which.min() - find the ROW of the max/min value
heaviest_row <- which.max(players$weight)
players[heaviest_row, c("nameFirst", "nameLast", "weight")]

shortest_row <- which.min(players$height)
players[shortest_row, c("nameFirst", "nameLast", "weight")]

# colSums() and colMeans() - fast column-wise summaries on numeric columns
# First select only numeric columns
numeric_cols <- sapply(players, is.numeric)
colMeans(players[ , numeric_cols], na.rm = TRUE)

# Calculate the mean weight with option to ignore/remove missing values
mean(players$weight, na.rm=TRUE)

# Date conversion - debut column is a string, convert to actual Date
# reformat the debut column to a date
class(players$debut)
players$debut_date <- as.Date(players$debut, format= "%Y-%m-%d")
class(players$debut_date)

# summary() on date columns shows earliest and latest dates
summary(players[, c("debut", "debut_date")])

# help(strptime) - shows all date format codes
help(strptime)

# G. na.strings — Protecting Real Values from Being Lost ──────────────────────

# In batting date: "NA" in lgID = National Association (a real league)
# Let's confirm this with a live comparison

# With na.strings = "" → "NA" is preserved as a string
as.data.frame(table(batting$lgID))
# Row 4: NA = 737 observations → these are National Association games

# Without na.strings = "" → "NA" becomes a true missing value (LOST!)
batting2 <- read.csv("data/raw/Batting.csv", stringsAsFactors = FALSE)
as.data.frame(table(batting2$lgID))
# NA row is gone — 737 historical records silently destroyed!
# Data cleaning decisions have real consequences for results.
rm(batting2)

# H. Cleaning: Handling Missing Values

# How many missing values are in the weight column?
sum(is.na(players$weight))

# Which rows have missing weight?
missing_weight <- which(is.na(players$weight))
head(missing_weight)

# Filter to ONLY rows with missing weight
players[is.na(players$weight), c("nameFirst", "nameLast", "weight")]

# Filter to rows where weight is NOT missing - the clean subset
players_clean <- players[!is.na(players$weight), ]
nrow(players)
nrow(players_clean)

# complete.cases() - keep only rows with NO missing values in ANY column
players_complete <- players[complete.cases(players), ]
nrow(players_complete)
# Is this good?

# Cleaning: Type coercion on messy string data ────────────────────────────────

# Real-world scenario: salary data with $ signs and commas
strings <- c("$1,500", "$9,000", "$4,500")
class(strings)

# gsub() — find a pattern, replace it with something else
?gsub
# \\$ = look for dollar sign ($ alone means end-of-line in regex)
# , = look for comma
# | = OR
strings_clean <- gsub(pattern = "\\$|,", replacement = "", x = strings)
strings_clean 

# Now convert to numeric
salaries <- as.numeric(strings_clean)
class(salaries)
mean(salaries)

# What if we skipped gsub()?
as.numeric(strings)

# Other useful string cleaning functions ──────────────────────────────────────

# toupper() / tolower() — fix inconsistent capitalization
messy_countries <- c("usa", "USA", "Usa", "canada", "CANADA")
tolower(messy_countries)    # standardize to lowercase
toupper(messy_countries)    # standardize to uppercase

# trimws() — remove leading/trailing whitespace (very common in imported data!)
messy_names <- c("  Alice", "Bruno  ", "  Chloe  ")
trimws(messy_names) 
trimws(messy_names, which = "left")   # remove only leading spaces
trimws(messy_names, which = "right")  # remove only trailing spaces

# nchar() — count characters in a string
nchar("hello")  
nchar(players$playerID[1])  # length of first playerID

# duplicated() — find duplicate rows
test_vec <- c("Alice", "Bruno", "Alice", "David", "Bruno")
duplicated(test_vec)
sum(duplicated(test_vec))

# Remove duplicate rows from a data frame
batting_dedup <- batting[!duplicated(batting), ]
nrow(batting) - nrow(batting_dedup)

# I. Filtering Data ───────────────────────────────────────────────────────────

# Method 1: which() + bracket notation
# Players born in New York in 1982
NY_players <- which(players$birthState == "NY" & players$birthYear == 1982)
keep_cols  <- c("playerID", "birthYear", "birthState", "nameFirst", "nameLast")
players[NY_players, keep_cols]

# Method 2: subset() — cleaner syntax for simple filters
subset(players,
       subset = (birthState == "NY" & birthYear == 1982),
       select = keep_cols)

# "Find all players born in Georgia (GA) after 1990.
#  Keep only playerID, nameFirst, nameLast, birthYear, birthState."
# ??? your code here
subset(players, subset = (birthState == "GA" & birthYear > 1990),
       select = c("playerID", "nameFirst", "nameLast", "birthYear", "birthState"))

# The %in% operator — filter by a LIST of values ──────────────────────────────
# Very commonly used in research! Much cleaner than chaining many | conditions

# The messy way (works but hard to read):
batting[batting$lgID == "AL" | batting$lgID == "NL", ]

# The clean way with %in%:
batting_modern <- batting[batting$lgID %in% c("AL", "NL"), ]
nrow(batting_modern)

# J. Sorting Data ─────────────────────────────────────────────────────────────

# order() returns INDEX positions of sorted values — use with brackets to sort
nums <- c(12, 6, 2, 5, 8)
order(nums) 
sort(nums)

# Key difference:
# order() → use when sorting a DATA FRAME (you need index positions)
# sort()  → use when sorting a standalone VECTOR

# Sort a data frame by birthYear ascending
players_mini <- players[1:10, 1:5]
players_mini[order(players_mini$birthYear), ]

# Sort descending — two equivalent methods
players_mini[order(players_mini$birthYear, decreasing = TRUE), ]
players_mini[order(-players_mini$birthYear), ]   # negative sign trick

# Sort by multiple columns: birthYear first, then birthMonth
players_mini[order(players_mini$birthYear, players_mini$birthMonth), ]

# rev() — reverse any vector
rev(1:5)
rev(sort(nums))    # same as sort(nums, decreasing = TRUE)


# K. Creating New Variables ───────────────────────────────────────────────────

# Merge first — we need birthYear from players in the batting data
# In R: merge()
# Think of merge() as joining two tables that share a common ID column.
merge_full <- merge(batting, players)
dim(merge_full)

# Filter to meaningful seasons: 200+ at bats, post-1950
filtered <- merge_full[which(merge_full$AB > 200 & merge_full$yearID >= 1950), ]
nrow(filtered)

# New variable: player age each season
filtered$age <- filtered$yearID - filtered$birthYear
summary(filtered$age)

# New variable: batting average (hits / at bats)
filtered$avg <- filtered$H / filtered$AB
summary(filtered$avg)

# New variable: era using ifelse()
filtered$era <- ifelse(filtered$yearID < 1961, "Pre-Expansion", "Expansion")
table(filtered$era)

# cut() — bin a continuous variable into categories ───────────────────────────
# Very useful in economics for creating age groups, income brackets, etc.

filtered$age_group <- cut(filtered$age,
                          breaks = c(0, 25, 30, 35, 100),
                          labels = c("Under 25", "25-29", "30-34", "35+"))
table(filtered$age_group)

# Create a batting average category
#  Below .250 = 'Low', .250-.300 = 'Average', Above .300 = 'High'
filtered$avg_cat <- cut(filtered$avg,
                        breaks = c(0, 0.250, 0.300, 1),
                        labels = c("Low", "Average", "High"))
table(filtered$avg_cat)


# L. Visualization: Histograms ────────────────────────────────────────────────
# A histogram is a graph that shows the distribution of a numerical variable.
# It groups the data into intervals, called bins, and shows how many observations fall into each bin.
# Basic histogram — one line
hist(players$height)

# Add labels and a title — always do this in real work!
hist(players$height,
     main  = "Distribution of MLB Player Heights",
     xlab  = "Height (inches)",
     ylab  = "Number of Players",
     col   = "steelblue",
     border = "white")

# Histogram of player ages in filtered data
hist(filtered$age,
     main  = "Age Distribution of Active MLB Players (Post-1950, 200+ AB)",
     xlab  = "Age",
     ylab  = "Frequency",
     col   = "coral",
     border = "white",
     breaks = 20)    # more bins for finer detail

summary(filtered$age)

# Change number of bins to show how it affects interpretation
par(mfrow = c(1, 2))   # display two plots side by side
hist(filtered$age, breaks = 5,  main = "Fewer bins",  col = "steelblue")
hist(filtered$age, breaks = 30, main = "More bins",   col = "coral")
par(mfrow = c(1, 1))   # reset to single plot layout


# M. Visualization: Scatterplots ──────────────────────────────────────────────

# Load the iris dataset — comes built into base R
# 150 flowers, 3 species, 4 measurements each
data(iris)
str(iris)

# Basic scatterplot
plot(iris$Petal.Length, iris$Petal.Width)

# Add labels, title, and color
plot(iris$Petal.Length, iris$Petal.Width,
     main  = "Petal Length vs Petal Width",
     xlab  = "Petal Length (cm)",
     ylab  = "Petal Width (cm)",
     col   = "steelblue",
     pch   = 16)    # pch = point shape (16 = filled circle)

# Add a reference line at the mean petal width
abline(h = mean(iris$Petal.Width), col = "red", lty = 2)
# h = horizontal line; lty = 2 means dashed line

# Add a trend line (linear regression line)
abline(lm(Petal.Width ~ Petal.Length, data = iris),
       col = "darkgreen", lwd = 2)


# Color code by species
plot(iris$Petal.Length, iris$Petal.Width,
     main  = "Petal Dimensions by Species",
     xlab  = "Petal Length (cm)",
     ylab  = "Petal Width (cm)",
     col   = iris$Species,   # R auto-assigns colors by factor level
     pch   = 16)

# Add a legend
legend("topleft",
       legend = levels(iris$Species),
       col    = 1:3,
       pch    = 16)

# Scatterplot matrix — pairs()
# Shows all pairwise relationships at once
pairs(iris,
      col = iris$Species,
      main = "Scatterplot Matrix: Iris Data")



# RESEARCH APPLICATION: Does Age Affect Batting Performance? ──────────────────
# Using the filtered baseball dataset to ask a real economics question:
# "Does a player's age affect their batting average?"

# Scatterplot: age vs batting average
plot(filtered$age, filtered$avg,
     main = "Age vs Batting Average (MLB, Post-1950)",
     xlab = "Player Age",
     ylab = "Batting Average (H/AB)",
     col  = "steelblue",
     pch  = 16,
     cex  = 0.5)    # cex = point size (0.5 = half size — less overplotting)

# Add a trend line
abline(lm(avg ~ age, data = filtered),
       col = "red", lwd = 2)

# Add reference line at the historical average batting average
abline(h = mean(filtered$avg, na.rm = TRUE),
       col = "black", lty = 2)


