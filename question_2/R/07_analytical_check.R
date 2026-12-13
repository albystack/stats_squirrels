# Optional analytical check of the normal-model simulation.
# Uses exactly the same fixed reference parameters.

nba <- read.csv("data/processed/nba_player_heights.csv")
results <- read.csv("question_2/results/q2_summary.csv")

mu0 <- results$us_mean_cm[1]
sigma0 <- results$us_individual_sd_cm[1]

# Calculate the statistic directly so this check works with base R.
z_value <- (mean(nba$height_cm) - mu0) / (sigma0 / sqrt(nrow(nba)))
if (requireNamespace("BSDA", quietly = TRUE)) {
  z_check <- BSDA::z.test(x = nba$height_cm, mu = mu0,
                         sigma.x = sigma0, alternative = "greater")
  stopifnot(isTRUE(all.equal(z_value, as.numeric(z_check$statistic))))
}

# Calculate the tail probability on a logarithmic scale.
# This avoids numerical underflow for an extremely small p-value.
log10_p <- pnorm(
  z_value,
  lower.tail = FALSE,
  log.p = TRUE
) / log(10)

analytical_results <- data.frame(
  z_statistic = z_value,
  log10_p_value = log10_p,
  alternative = "greater"
)

write.csv(
  analytical_results,
  "question_2/results/q2_analytical_check.csv",
  row.names = FALSE
)

cat("Analytical z-statistic:", z_value, "\n")
cat("log10 of analytical p-value:", log10_p, "\n")
cat("Monte Carlo exceedances:", results$exceedances[1], "\n")
cat("Monte Carlo 95% upper bound:", results$mc_upper_95[1], "\n")
