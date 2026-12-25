# Bengals Pass Defense Analysis (2025)

How do throw depth and offensive tempo relate to the yards the Cincinnati Bengals defense gave up on pass plays in the 2025 NFL season? This project explores that question in R with play-by-play data from [nflverse](https://github.com/nflverse), using summary plots and a multiple linear regression.

## Data

`bengals_defense_2025.csv` has 533 pass plays run against the Bengals. Plays with no recorded air yards, such as sacks, are left out.

| Column | Meaning |
| --- | --- |
| `play_id` | Play identifier, unique only within a game |
| `air_yards` | How far downfield the pass was thrown, relative to the line of scrimmage |
| `no_huddle` | 1 if the offense skipped the huddle, 0 if it huddled |
| `yards_gained` | Yards gained on the play (the outcome) |

## Results

The regression model is `yards_gained ~ air_yards + no_huddle`.

| Term | Estimate | 95% CI | p-value |
| --- | --- | --- | --- |
| Intercept | 7.21 | 6.17 to 8.25 | < 0.001 |
| `air_yards` | 0.11 | 0.03 to 0.19 | 0.010 |
| `no_huddle` | -2.78 | -6.02 to 0.46 | 0.092 |

- **Deeper throws gained slightly more.** Each extra air yard goes with about 0.11 more yards gained, holding tempo constant.
- **There is no clear tempo effect.** No-huddle plays averaged 5.2 yards and huddle plays 8.0, but only 36 of the 533 plays were no-huddle, and the difference is not significant at the 5% level.
- **The model explains very little.** R² is 0.018, so throw depth and tempo account for about 2% of the variation in yards gained.

These are associations in one team's season, not causal effects. Yards gained is also right-skewed, with a median of 5 and a maximum of 68, so the linear model is a rough fit.

## Running it

Open `Bengals Defense Project.Rproj` in RStudio and run `Script.R`. It installs the packages it needs, downloads the 2025 play-by-play data with `nflreadr`, rebuilds the CSV, and produces the plots and the model.

## Files

- `Script.R`: data preparation, plots and regression
- `bengals_defense_2025.csv`: the filtered dataset
- `Bengals Defense Project.Rproj`: RStudio project file
