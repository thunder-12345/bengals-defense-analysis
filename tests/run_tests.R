# Run from the project folder: Rscript tests/run_tests.R
source("R/models.R")
set.seed(1)

test <- function(name, code) {
  force(code)
  cat("ok -", name, "\n")
}
near <- function(a, b, tolerance) all(abs(a - b) <= tolerance)
simulate <- function(n, slope = 0.5) {
  plays <- data.frame(play_id = seq_len(n), air_yards = runif(n, -5, 40), no_huddle = rbinom(n, 1, .3))
  plays$yards_gained <- 3 + slope * plays$air_yards - 2 * plays$no_huddle + rnorm(n)
  plays
}
plays <- read_plays()

test("the dataset matches the README", {
  stopifnot(nrow(plays) == 533, sum(plays$no_huddle) == 36, median(plays$yards_gained) == 5, max(plays$yards_gained) == 68)
})

test("the regression matches the README table", {
  model <- fit_linear(plays)
  stopifnot(near(coef(model), c(7.21, 0.11, -2.78), .005),
            near(confint(model)["air_yards", ], c(.03, .19), .005),
            near(confint(model)["no_huddle", ], c(-6.02, .46), .005),
            near(summary(model)$r.squared, .018, .0005))
})

test("a changed or incomplete file is rejected", {
  path <- tempfile(fileext = ".csv")
  for (bad in list(plays[, -1], transform(plays, air_yards = NA), transform(plays, no_huddle = 2))) {
    write.csv(bad, path, row.names = FALSE)
    stopifnot(inherits(try(read_plays(path), silent = TRUE), "try-error"))
  }
})

test("the linear fit recovers known coefficients", {
  stopifnot(near(coef(fit_linear(simulate(5000))), c(3, .5, -2), .15))
})

test("bootstrap intervals contain the estimate", {
  ci <- bootstrap_ci(plays, B = 200)
  estimate <- coef(fit_linear(plays))
  stopifnot(all(ci[, 1] < estimate), all(ci[, 2] > estimate))
})

test("cross-validation prefers the right model when there is a real effect", {
  data <- simulate(300)
  average <- cv_rmse(data, function(d) lm(yards_gained ~ 1, d), repeats = 2)
  linear <- cv_rmse(data, fit_linear, repeats = 2)
  stopifnot(linear < average, near(linear, 1, .15))
})

test("two-part predictions are valid and move in opposite directions with depth", {
  p <- predict_two_part(fit_two_part(plays), data.frame(air_yards = c(0, 15, 30), no_huddle = 0))
  stopifnot(p$chance > 0, p$chance < 1, diff(p$chance) < 0, diff(p$size) > 0)
})

test("the depth table counts every play once", {
  stopifnot(sum(depth_table(plays)$plays) == nrow(plays))
})
cat("All tests passed\n")
