# Load necessary libraries/packages
for (package in c("tidyverse", "nflreadr")) {
  if (!requireNamespace(package, quietly = TRUE)) install.packages(package)
}

library(nflreadr)
library(tidyverse)

pbp <- load_pbp(2025)

# Filter data set
bengals_defense <- pbp |>
  filter(
    defteam == "CIN",
    play_type == "pass",
    !is.na(air_yards),
    !is.na(yards_gained),
    !is.na(no_huddle)
  ) |>
  select(play_id, air_yards, no_huddle, yards_gained)

# Create csv file with new dataset
write.csv(bengals_defense, "bengals_defense_2025.csv", row.names = FALSE)

# Outcome variable: yards_gained histogram and five number summary
ggplot(bengals_defense, aes(x = yards_gained)) +
  geom_histogram(binwidth = 5, fill = "steelblue", color = "white") +
  labs(title = "Distribution of Yards Gained (Against Bengals Defense 2025)",
       x = "Yards Gained", y = "Count")

summary(bengals_defense$yards_gained)

# Numeric predictor: air_yards histogram and five number summary
ggplot(bengals_defense, aes(x = air_yards)) +
  geom_histogram(binwidth = 5, fill = "darkorange", color = "white") +
  labs(title = "Distribution of Air Yards on Pass Plays",
       x = "Air Yards", y = "Count")

summary(bengals_defense$air_yards)

# Bivariate: air_yards vs yards_gained scatterplot
ggplot(bengals_defense, aes(x = air_yards, y = yards_gained)) +
  geom_point(alpha = 0.4, color = "steelblue") +
  geom_smooth(method = "lm", se = FALSE, color = "red") +
  labs(title = "Air Yards vs. Yards Gained",
       x = "Air Yards", y = "Yards Gained")

# Categorical Predictor: huddle bar plot and frequencies
ggplot(bengals_defense, aes(x = factor(no_huddle))) +
  geom_bar(fill = c("steelblue", "darkorange")) +
  labs(title = "Huddle vs. No-Huddle Pass Plays (Distribution of Offensive Tempo)",
       x = "Play Type (0 = Huddle, 1 = No Huddle)", y = "Count")

table(bengals_defense$no_huddle)

# Bivariate: yards_gained by huddle type boxplot
ggplot(bengals_defense, aes(x = factor(no_huddle), y = yards_gained)) +
  geom_boxplot() +
  labs(title = "Yards Gained by Huddle Type (Offensive Tempo)",
       x = "Play Type (0 = Huddle, 1 = No Huddle)", y = "Yards Gained")

# Multiple regression 
model <- lm(yards_gained ~ air_yards + no_huddle, data = bengals_defense)
summary(model)

# Multivariate plot
ggplot(bengals_defense, aes(x = air_yards, y = yards_gained, color = factor(no_huddle))) +
  geom_point(alpha = 0.4) +
  geom_smooth(method = "lm", se = FALSE) +
  labs(title = "Air Yards vs. Yards Gained by Huddle Type",
       x = "Air Yards", y = "Yards Gained", color = "Huddle (0 = Yes, 1 = No)")
