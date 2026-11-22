# Question 2: simulate mean heights under a normal US benchmark
# Alternative: NBA players have a greater mean height.
# The estimated reference parameters are treated as fixed

# 1. Read the prepared datasets.
nba <- read.csv("data/processed/nba_player_heights.csv")
us <- read.csv("data/processed/us_male_heights.csv")

stopifnot(
  nrow(nba) > 1,
  nrow(us) > 1,
  anyDuplicated(nba$player_id) == 0,
  anyDuplicated(us$participant_id) == 0,
  all(is.finite(nba$height_cm)),
  all(is.finite(us$height_cm)),
  all(us$age >= 20),
  all(is.finite(us$exam_weight)),
  all(us$exam_weight > 0)
)

# 2. Calculate the weighted US reference parameters
prob <- us$exam_weight / sum(us$exam_weight)

mu0 <- sum(prob * us$height_cm)

sigma0 <- sqrt(sum(
  prob * (us$height_cm - mu0)^2
))

# 3. Calculate the observed NBA mean and height gap
n <- nrow(nba)
observed_mean <- mean(nba$height_cm)
height_gap <- observed_mean - mu0

# 4. Simulate independent groups under the null model
B <- 10000L
seed <- 27312026L
set.seed(seed)

simulated_means <- numeric(B)

for (b in seq_len(B)) {
  simulated_heights <- rnorm(
    n,
    mean = mu0,
    sd = sigma0
  )
  
  simulated_means[b] <- mean(simulated_heights)
}

# 5. Count simulated means at least as large as the NBA mean
exceedances <- sum(simulated_means >= observed_mean)
mc_tail_fraction <- exceedances / B

# One-sided 95% upper bound for Monte Carlo uncertainty
# Zero exceedances do not establish that the probability is zero
mc_upper_95 <- if (exceedances == B) {
  1
} else {
  qbeta(0.95, exceedances + 1, B - exceedances)
}

# 6. Save the simulation and numerical summary
dir.create(
  "question_2/results",
  recursive = TRUE,
  showWarnings = FALSE
)

results <- data.frame(
  model = "Normal, fixed estimated US parameters",
  alternative = "greater",
  nba_n = n,
  us_reference_n = nrow(us),
  nba_mean_cm = observed_mean,
  us_mean_cm = mu0,
  us_individual_sd_cm = sigma0,
  height_gap_cm = height_gap,
  simulations = B,
  exceedances = exceedances,
  mc_tail_fraction = mc_tail_fraction,
  mc_upper_95 = mc_upper_95,
  theoretical_mean_sd_cm = sigma0 / sqrt(n),
  simulated_mean_cm = mean(simulated_means),
  simulated_sd_cm = sd(simulated_means),
  seed = seed
)

write.csv(
  results,
  "question_2/results/q2_summary.csv",
  row.names = FALSE
)

write.csv(
  data.frame(
    replicate = seq_len(B),
    mean_height_cm = simulated_means
  ),
  "question_2/results/q2_null_means.csv",
  row.names = FALSE
)

# 7. Print the main findings and simulation checks.
cat("NBA players:", n, "\n")
cat("NBA mean:", round(observed_mean, 2), "cm\n")
cat("US reference mean:", round(mu0, 2), "cm\n")
cat("Height gap:", round(height_gap, 2), "cm\n")
cat("Exceedances:", exceedances, "out of", B, "\n")
cat("95% Monte Carlo upper bound:", mc_upper_95, "\n")

cat("\nSimulation checks:\n")
cat("Expected centre:", mu0, "cm\n")
cat("Simulated centre:", mean(simulated_means), "cm\n")
cat("Expected SD of means:", sigma0 / sqrt(n), "cm\n")
cat("Simulated SD of means:", sd(simulated_means), "cm\n")