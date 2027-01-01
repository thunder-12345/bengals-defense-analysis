# Goes past the linear regression in Script.R, using the saved CSV (no download).
# Run from the project folder: Rscript deeper_analysis.R
# Writes outputs/results.txt and the figures in outputs/.
library(ggplot2)
source("R/models.R")
set.seed(2025)

plays <- read_plays()
linear <- fit_linear(plays)
two_part <- fit_two_part(plays)

sink("outputs/results.txt")
cat("Bengals pass defense 2025:", nrow(plays), "plays\n")

cat("\n1. Linear model with bootstrap 95% intervals (2,000 resamples)\n")
print(round(cbind(estimate = coef(linear), bootstrap_ci(plays)), 3))

cat("\n2. Error on unseen plays, in yards (10-fold cross-validation, 20 repeats)\n")
models <- list(
  "Always predict the average" = function(d) lm(yards_gained ~ 1, d),
  "Linear" = fit_linear,
  "Smooth curve (GAM)" = function(d) mgcv::gam(yards_gained ~ s(air_yards) + no_huddle, data = d))
print(round(sapply(models, function(fit) cv_rmse(plays, fit)), 3))

cat("\n3. What happens at each throw depth (air yards)\n")
print(round(depth_table(plays), 1))

cat("\n4. Two-part model\n")
cat("Chance the play gains yards (logistic, odds ratios):\n")
print(round(cbind(odds_ratio = exp(coef(two_part$chance)), exp(confint.default(two_part$chance))), 3))
cat("Yards when it does (gamma, multipliers):\n")
print(round(cbind(multiplier = exp(coef(two_part$size)), exp(confint.default(two_part$size))), 3))
sink()

save_plot <- function(plot, name) ggsave(file.path("outputs", name), plot, width = 8, height = 4.5, dpi = 150, bg = "white")

save_plot(ggplot(plays, aes(air_yards, yards_gained)) +
  geom_point(alpha = .35, colour = "grey40") +
  geom_smooth(method = "lm", formula = y ~ x, colour = "#FB4F14", fill = "#FB4F14", alpha = .2) +
  labs(title = "Throw depth alone says little about yards gained",
       x = "Air yards", y = "Yards gained") + theme_minimal(13), "air_yards_vs_yards_gained.png")

grid <- data.frame(air_yards = -5:35, no_huddle = 0)
curves <- predict_two_part(two_part, grid)
panels <- c("Chance of gaining yards (%)", "Yards when the play gains")
long <- data.frame(air_yards = rep(grid$air_yards, 2), value = c(100 * curves$chance, curves$size),
                   panel = factor(rep(panels, each = nrow(grid)), panels))
save_plot(ggplot(long, aes(air_yards, value)) + geom_line(linewidth = 1.2, colour = "#FB4F14") +
  facet_wrap(~panel, scales = "free_y") + expand_limits(y = 0) +
  labs(title = "Deep throws fail more often but gain more when they work",
       subtitle = "Two-part model, huddle plays", x = "Air yards", y = NULL) + theme_minimal(13), "two_part_model.png")
cat("Wrote outputs/\n")
