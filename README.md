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
- **There is no clear tempo effect.** No-huddle plays averaged 5.2 yards and huddle plays 8.0, but only 36 of the 533 plays were no-huddle, and the difference is not significant at the 5% level. (Bootstrap intervals, below, are less cautious.)
- **The model explains very little.** R² is 0.018, so throw depth and tempo account for about 2% of the variation in yards gained.

These are associations in one team's season, not causal effects. Yards gained is also right-skewed, with a median of 5 and a maximum of 68, so the linear model is a rough fit.

## Going deeper

`deeper_analysis.R` asks why the linear model explains so little. Full output is in [`outputs/results.txt`](outputs/results.txt).

**Deep throws fail more often but gain more when they work.** The two effects mostly cancel out, which is why a straight line finds almost nothing.

| Air yards | Plays | Gained yards | Yards when gained | Yards per play |
| --- | ---: | ---: | ---: | ---: |
| 0 or less | 120 | 72.5% | 9.0 | 6.3 |
| 1 to 5 | 160 | 76.2% | 9.6 | 7.3 |
| 6 to 10 | 92 | 56.5% | 12.0 | 6.8 |
| 11 to 15 | 67 | 56.7% | 18.6 | 10.5 |
| 16 to 20 | 43 | 44.2% | 21.2 | 9.4 |
| Over 20 | 51 | 31.4% | 32.1 | 10.1 |

![Two-part model: chance of gaining yards falls with depth while yards gained rises](outputs/two_part_model.png)

- **Two-part model.** A logistic model for whether the play gains yards, and a gamma model for how many. Each extra air yard cuts the odds of a gain by about 6% (95% CI 4% to 8%) and raises the size of a gain by about 4% (3% to 5%).
- **Prediction.** On unseen plays, the linear model misses by 9.60 yards, a smooth curve by 9.57, and always guessing the average by 9.64. Throw depth and tempo barely help predict a single play.
- **Bootstrap intervals.** Resampling plays, which doesn't assume normal errors, gives 0.00 to 0.23 for `air_yards` and -4.69 to -0.62 for `no_huddle`. The tempo interval excludes zero here but not in the table above, so treat that effect as unsettled, especially with 36 no-huddle plays.

The data has no completion column, so "gained yards" means a gain above zero. That isn't quite the same as a completed pass.

## Running it

Open `Bengals Defense Project.Rproj` in RStudio and run `Script.R`. It installs any missing packages, downloads the 2025 play-by-play data with `nflreadr`, rebuilds the CSV, and produces the plots and the model.

The deeper analysis and the tests use the saved CSV, so they need no download. Run them from the project folder:

```bash
Rscript deeper_analysis.R    # needs ggplot2; rewrites outputs/
Rscript tests/run_tests.R    # needs only R
```

The tests check that the dataset and regression match the numbers above, that malformed data is rejected, and that the models recover known effects from simulated plays.

## Files

- `Script.R`: data preparation, plots and regression
- `deeper_analysis.R`: two-part model, cross-validation and bootstrap
- `R/models.R`: functions used by the deeper analysis and the tests
- `outputs/`: results and figures
- `tests/run_tests.R`: tests
- `bengals_defense_2025.csv`: the filtered dataset
- `Bengals Defense Project.Rproj`: RStudio project file
