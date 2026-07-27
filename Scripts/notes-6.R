# Notes-6
# Ping Yang
# Date: 7/15/2026
# The tidyverse, Part II: dplyr continued, readxl, googlesheets4, ggplot2
# ECON 4001/6011 -- R Coding, Summer 2025
# Data: flower.xls, flower.txt, squid.xlsx, Master.csv

library(tidyverse)
library(dplyr)
library(readr)
library(readxl)
library(ggplot2)
library(googlesheets4)


# =====================================================================
# 0. AGENDA + RECAP
# =====================================================================
# Last time: packages vs libraries, readr import (read_csv/read_delim),
# tidy data, and the first 6 dplyr verbs (filter, arrange, select,
# mutate, rename, group_by) plus the pipe.
# Today: one more dplyr verb (summarize, and its modern helper across),
# how to import Excel and Google Sheets data, and our first real R
# visualizations with ggplot2.


# =====================================================================
# 1. dplyr, CONTINUED: summarize() and across()
# =====================================================================

# Quick recap: group_by() doesn't change what prints, it tags a data
# frame so the NEXT verb computes separately within each group.
# summarize() is the verb that's almost always paired with group_by():
# it collapses each group down to a single summary row.

batting <- read_csv("data/raw/Batting.csv", na = "")

batting |>
  group_by(lgID) |>
  summarize(
    avgHR = mean(HR, na.rm = TRUE), #average home runs per player-season, by league
    totalG = sum(G, na.rm = TRUE), #total games played, summed across all player-seasons, by league
    n_seasons = n(),  #number of player-season records in each league
    n_players = n_distinct(playerID) #unique players in each league
    )

# n() (no arguments!) is a special dplyr helper that only works inside (context-dependent)
# n() is counting the number of ROWS in each group with zero regard for content


# --- across(): applying one function to MANY columns at once -----------
# Older dplyr code (and a lot of what you'll find in older tutorials)
# used "scoped verbs" like mutate_if(), mutate_at(), mutate_all(). These
# are now considered legacy/deprecated. The modern replacement is a
# single verb, across(), used inside mutate() or summarize().

# Import the flower data to demonstrate. NOTE: read_excel(), like
# read_csv(), NEVER auto-converts strings to factors -- so treat and
# nitrogen come in as plain character columns.
flower1 <- read_excel("data/raw/flower.xls")
str(flower1)
sapply(flower1, class)


# treat and nitrogen are categorical variables (tip/notip;
# low/medium/high) -- ideal candidates for factors. 
mutate_if(flower1, is.character, as.factor)


# The modern, non-deprecated way: across() inside mutate()
# where() - select columns by some property, which is also a tydyverse-specific helper
flower1 <- flower1 |>
  mutate(across(where(is.character), as.factor))
str(flower1)

# Use across() to round every NUMERIC column in flower1 to 1 decimal
# place. (Hint: the function you want to apply is round, and it needs
# an extra argument)

flower1 <- flower1 |> 
  mutate(across(where(is.numeric), ~ round(.x, 1)))
# across() needs to apply round() separately yo every numeric column it finds
# .x is a stand-in for "whatever column across() is currently working on
# ~ in front is what activates that shorthand
# a bare function name like round or as.factor alone doesn't need it

# =====================================================================
# 2. IMPORTING EXCEL FILES WITH readxl
# =====================================================================

# Base R has NO native way to open .xls or .xlsx files -- readxl fills
# that gap. Its two core functions:
#   read_excel()  -- works for BOTH .xls and .xlsx (auto-detects)
#   excel_sheets() -- lists the sheet names in a workbook before import

excel_sheets("data/raw/squid.xlsx")

squid <- read_excel("data/raw/squid.xlsx")
str(squid)
summary(squid)

# read_excel() always returns an object of class tbl_df (a tibble),
# just like read_csv(). This matters for the year, month, and maturity.stage columns
# because tibbles/readxl never auto-convert to factors, these
# stay numeric/integer on import -- if we want them treated as
# categorical (as HW3 will require), we have to convert them ourselves,
# the same way we just fixed flower1's character columns.

squid <- squid |>
  mutate(
    Fmonth = as.factor(month),
    Fyear  = as.factor(year),
    Fmaturity = as.factor(maturity.stage)
  )
str(squid)


# Use excel_sheets() and read_excel() to check flower.xls for multiple sheets
excel_sheets("data/raw/flower.xls")
dim(flower1)


# =====================================================================
# 3. googlesheets4: IMPORTING FROM A LIVE URL
# =====================================================================
# googlesheets4 pulls a Google Sheet directly into R using its URL.
# The FIRST time you run this in a session, a browser window opens
# asking you to authenticate and grant tidyverse permission to your
# Google account -- this is a one-time-per-session interruption, not
# a bug. Because this requires a live Google login, we'll watch this
# as a demo rather than everyone running it at once.

example_URL <- "https://docs.google.com/spreadsheets/d/1U6Cf_qEOhiR9AZqTqS3mbMF3zt2db48ZP5v3rkrAEJY/edit?gid=780868077#gid=780868077"
read_sheet(example_URL)



# =====================================================================
# 4. ggplot2: VISUALIZATION
# =====================================================================
# A system for declaratively creating graphics, build a plot in LAYERS, stacked
# with +. The three layers that matter most:
#   1. data       -- which data frame to plot
#   2. aes()      -- which columns map to which visual properties (x, y,
#                    color, shape...) -- "aesthetic mappings"
#   3. geom_...() -- how the data are actually drawn (points, lines...)

# In most cases you start with ggplot(), supply a dataset and aesthetic mapping with ase().
# Then add on layers like geom_point() or geom_histogram(); scales likescale_colour_brewer(), 
# faceting specifications like facet_wrap() and coordinate systems like coord_flip().

# --- Layer 1+2: set up axes and data, but no geometry yet -----------------
ggplot(mapping = aes(x = weight, y = shootarea), data = flower1)

# The plot above shows a blank grid with axes but nothing plotted.
# ggplot() sets up the coordinate system
# but doesn't know HOW to draw the data until you add a geometry.

# --- add geom_point() for a scatter plot -----------------------------------
ggplot(aes(x = weight, y = shootarea), data = flower1) +
  geom_point()

# add + geom_line() to the same plot look like if the data isn't sorted by weight
ggplot(aes(x = weight, y = shootarea), data = flower1) +
  geom_point() +
  geom_line()
# A messy zig-zag -- geom_line() connects points in the ORDER
# they appear in the data frame, not in sorted x-order

# --- geom_smooth() adds a trend line ----------------------------------
ggplot(mapping = aes(x = weight, y = shootarea), data = flower1) +
  geom_point() +
  geom_smooth()
# by default this uses LOESS (locally estimated scatterplot smoothing)
# when n < 1000 -- a flexible, wiggly, non-linear trend line

# force a straight OLS trend line and drop the confidence ribbon
ggplot(aes(x = weight, y = shootarea), data = flower1) +
  geom_point() +
  geom_smooth(formula = y~x, method = "lm", se = FALSE)

# ----Adding scales using scale_{aesthetic}_{type}()
# {aesthetic} = which mapping you're controlling — colour, fill, x, y, 
#  size, shape, etc. (whatever you set inside aes())
# {type} = what kind of scale you want to apply to it
ggplot(flower1, aes(x = weight, y = shootarea, colour = nitrogen)) +
  geom_point(size = 2) +
  scale_colour_viridis_d() + 
  #control the colour aesthetic, using the viridis palette (colour scheme), for discrete dara
  theme_light()

# --- adding a third variable via color ----------------------------------
# putting aes(color=...) inside a specific geom colors ONLY that geom
ggplot(aes(x = weight, y = shootarea), data = flower1) +
  geom_point() +
  geom_smooth(aes(color = nitrogen), method = "lm", se = FALSE)


# ggplot automatically got the category labels (low/medium/high) for the legend 
# directly from the factor's levels -- this is one of several
# reasons we bothered converting character columns to factors.

# putting aes(color=...) in the universal ggplot() call instead colors
# BOTH the points and the smooth line consistently
ggplot(aes(x = weight, y = shootarea, color = nitrogen), data = flower1) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE)


# --- facet_grid(): small multiples ---------------------------------------
ggplot(aes(x = weight, y = shootarea, color = nitrogen), data = flower1) +
  geom_point() +
  geom_smooth(method = "lm", se = FALSE) +
  facet_grid(block ~ treat)
# the ~ means "according to" -- rows are split by block, columns by treat

# name and save a figure object, and vary point SHAPE by nitrogen too
figure1 <- ggplot(aes(x = weight, y = shootarea, color = nitrogen), data = flower1) +
  geom_point(aes(shape = nitrogen), size = 2) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_grid(block ~ treat)
figure1


# --- labels, legends, and captions ---------------------------------------
figure1 +
  xlab("Weight of flower (g)") +
  ylab(bquote("Shoot area" ~ (cm^2))) +
  labs(   #Text label
    shape = "Nitrogen \nConcentration",
    color = "Nitrogen \nConcentration",
    caption = "Regression assumptions are unvalidated",
    title = "Flower Data"
  ) +
  theme_minimal()
# other built-in themes: theme_classic(), theme_bw(), theme_minimal()
# theme() function examples

# We used \n inside the labs(shape=..., color=...) string. 
# it forces a line break in the legend title text -- useful when a
# label is too long to fit on one line next to the legend key.


# --- adding a reference line ----------------------------------------------
mean(flower1$shootarea)

figure1 +
  xlab("Weight of flower (g)") +
  ylab(bquote("Shoot area" ~ (cm^2))) +
  labs(shape = "Nitrogen \nConcentration", color = "Nitrogen \nConcentration") +
  geom_hline(aes(yintercept = mean(flower1$shootarea)), linewidth = 0.5, color = "black", linetype = 3) +
  theme_light()

# save the image to your output folder
ggsave("output/scatter1_flower1.jpg")



# Using players (from last lecture -- re-import if needed) or
# Master.csv, build a scatter plot of height (x) vs weight (y), colored
# by bats (left/right/switch). Add a straight lm trend line with no
# confidence ribbon.
players <- read_csv("data/raw/Master.csv")

ggplot(aes(x = height, y = weight, color = bats), data = players) +
  geom_point(alpha = 0.3) +
  geom_smooth(method = "lm", se = FALSE) +
  xlab("Height (in)") +
  ylab("Weight (lb)") +
  theme_light()


# =====================================================================
# 5. RESEARCH EXAMPLE: Has player size grown over time?
# =====================================================================
# Question: economists studying labor markets sometimes track physical
# human-capital trends (nutrition, training, specialization) over time.
# Has the average MLB player gotten taller and heavier across debut
# decades -- and could that reflect something beyond "baseball got
# better," like improvements in nutrition, sports science, or
# selection effects as the talent pool professionalized?


size_by_decade <- players |>
  filter(!is.na(height), !is.na(weight), !is.na(debut)) |>
  mutate(debutYear = as.numeric(substr(debut, 1, 4)),
         decade = floor(debutYear / 10) * 10) |>
  group_by(decade) |>
  summarize(
    avgHeight = mean(height, na.rm = TRUE),
    avgWeight = mean(weight, na.rm = TRUE),
    n = n()
  )
size_by_decade

ggplot(aes(x = decade, y = avgWeight), data = size_by_decade) +
  geom_point() +
  geom_line() +
  xlab("Debut Decade") +
  ylab("Average Player Weight (lb)") +
  ggtitle("Average MLB Player Weight by Debut Decade") +
  theme_light()

