#Key: RScript for Exercise 3 (revised)
#Summer 2025, GATech


#1 Metadata (required) and working directory update (optional)
setwd('/Users/YOURNAME/OneDrive/Desktop/GATech/R/R-Summer25')

# Loading libraries
library(tidyverse)   # loads readxl, dplyr, ggplot2, etc.
library(readxl)


#2 Import squid.xlsx directly using read_excel() -- 2 points
squid <- read_excel("data/raw/squid.xlsx")
str(squid)
summary(squid)

#2A There are 519 observations and 13 variables -- 2 points


#3 Recode year, month, and maturity.stage as factors using mutate() + across() -- 3 points
squid <- squid |>
  mutate(across(c(year, month, maturity.stage), as.factor,
                .names = "F{.col}"))

# .names = "F{.col}" creates new columns Fyear, Fmonth, Fmaturity.stage
# rename Fmaturity.stage to Fmaturity to match the rest of the script/exercise
squid <- squid |>
  rename(Fmaturity = Fmaturity.stage)

str(squid)


#4 Observations per month-year combination using dplyr -- 4 points
month_year_counts <- squid |>
  group_by(Fmonth, Fyear) |>
  summarize(n = n(), .groups = "drop")
month_year_counts

# cross-check with base R
table(squid$Fmonth, squid$Fyear)

#4A According to the table, 1990 and 1991 have the most observations and 1989 has the least.
squid |>
  group_by(Fyear) |>
  summarize(n = n())


#5A Which observation has the outlier? -- 5 points
which(squid$nid.length > 400)   # The 11th observation is the outlier with a value of 430.2

#5B Confirm the value of the 11th observation
squid$nid.length[11]

#5C Reassign the value of the 11th observation
squid$nid.length[11] <- 43.2
squid$nid.length[11]


#6 Summary statistics by maturity stage using dplyr + across() -- 4 points
maturity_summary <- squid |>
  group_by(Fmaturity) |>
  summarize(
    meanDML = mean(DML, na.rm = TRUE),
    meanWeight = mean(weight, na.rm = TRUE),
    meanOvaryWeight = mean(ovary.weight, na.rm = TRUE)
  ) |>
  mutate(across(where(is.numeric), ~ round(.x, 1)))
maturity_summary


#7 Boxplot of DML by Fmaturity -- 4 points
ggplot(squid, aes(x = Fmaturity, y = DML)) +
  geom_boxplot() +
  xlab("Maturity Stage") +
  ylab("Dorsal Mantle Length (mm)") +
  ggtitle("DML by Maturity Stage") +
  theme_classic()

ggsave("output/DML-by-Maturity-Boxplot.jpeg")

#7A Yes -- DML generally increases with maturity stage, though there is
# overlap between adjacent stages (e.g., stage 3 and stage 4 boxes
# overlap somewhat).


#8 Scatter plot of DML on the x-axis and weight on the y-axis -- 4 points
plot(squid$DML, squid$weight)

# definitely not linear! the data may be increasing at an increasing rate

# or via ggplot2 syntax
ggplot(squid, aes(x = DML, y = weight)) +
  geom_point() +
  xlab("Dorsal Mantle Length") +
  ylab("Weight") +
  theme_light()

ggsave("output/DML-Weight-Scatter.jpeg")


#9 Pairs plot -- 4 points
pairs(squid[, c("DML", "weight", "eviscerate.weight", "ovary.weight", "nid.length", "nid.weight")])

# save pairs plot to a file (base R plots need to be wrapped in a device)
jpeg("output/Pairs.jpeg")
pairs(squid[, c("DML", "weight", "eviscerate.weight", "ovary.weight", "nid.length", "nid.weight")])
dev.off()


#10 Square root transform ovary weight -- 4 points
squid <- squid |>
  mutate(ovary.weight.sqrt = sqrt(ovary.weight))

# ggplot scatter: DML (x) vs sqrt(ovary.weight) (y), colored by Fmaturity -- 4 points
ggplot(squid, aes(x = DML, y = ovary.weight.sqrt, color = Fmaturity)) +
  geom_point(size = 2) +
  labs(color = "Stage of Maturity") +
  theme_classic() +
  xlab("DML (mm)") +
  ylab("Square Root Ovary Weight (g)")

ggsave("output/DML-OvaryWeight-Scatter.jpeg")
