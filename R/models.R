# Functions behind deeper_analysis.R. Base R plus mgcv, which ships with R.

EXPECTED_COLUMNS <- c("play_id", "air_yards", "no_huddle", "yards_gained")

read_plays <- function(path = "bengals_defense_2025.csv") {
  plays <- read.csv(path)
  stopifnot(identical(names(plays), EXPECTED_COLUMNS), !anyNA(plays), all(plays$no_huddle %in% 0:1))
  plays
}

fit_linear <- function(plays) lm(yards_gained ~ air_yards + no_huddle, data = plays)

# 95% percentile intervals from resampling plays. Unlike the usual lm intervals,
# these do not assume the errors are normal or equally spread.
bootstrap_ci <- function(plays, B = 2000) {
  draws <- replicate(B, coef(fit_linear(plays[sample(nrow(plays), replace = TRUE), ])))
  t(apply(draws, 1, quantile, c(.025, .975)))
}

# Repeated k-fold cross-validation: average error on plays the model has not seen.
cv_rmse <- function(plays, fit, k = 10, repeats = 20) {
  mean(replicate(repeats, {
    fold <- sample(rep(seq_len(k), length.out = nrow(plays)))
    errors <- unlist(lapply(seq_len(k), function(i) {
      held_out <- plays[fold == i, ]
      held_out$yards_gained - predict(fit(plays[fold != i, ]), held_out)
    }))
    sqrt(mean(errors^2))
  }))
}

# Two-part model: how often a throw gains yards, and how many when it does.
fit_two_part <- function(plays) {
  list(chance = glm(yards_gained > 0 ~ air_yards + no_huddle, binomial, data = plays),
       size = glm(yards_gained ~ air_yards + no_huddle, Gamma(link = "log"),
                  data = plays[plays$yards_gained > 0, ]))
}

predict_two_part <- function(model, newdata) {
  data.frame(chance = predict(model$chance, newdata, type = "response"),
             size = predict(model$size, newdata, type = "response"))
}

depth_table <- function(plays) {
  depth <- cut(plays$air_yards, c(-Inf, 0, 5, 10, 15, 20, Inf),
               labels = c("0 or less", "1 to 5", "6 to 10", "11 to 15", "16 to 20", "Over 20"))
  do.call(rbind, lapply(split(plays$yards_gained, depth), function(y)
    data.frame(plays = length(y), gained_pct = 100 * mean(y > 0),
               yards_when_gained = mean(y[y > 0]), yards_per_play = mean(y))))
}
