# Question 3 - Sampling Distributions
# Monte Carlo sampling under a normal null model
# Author: Mehdi

# 1. Load the reference data
us_heights <- read.csv("data/processed/us_male_heights.csv")

# Extract heights and sampling probabilities
heights <- us_heights$height_cm
probs <- us_heights$sample_probability

# Validate the reference data
validate_reference_data <- function(heights, probs) {
  stopifnot(
    is.numeric(heights),
    is.numeric(probs),
    length(heights) > 0,
    length(heights) == length(probs),
    all(is.finite(heights)),
    all(is.finite(probs)),
    all(heights > 0),
    all(probs >= 0),
    abs(sum(probs) - 1) < 1e-8
  )
}

validate_reference_data(heights, probs)

# Check consistency with NHANES examination weights
weights <- us_heights$exam_weight

stopifnot(
  is.numeric(weights),
  length(weights) == length(probs),
  all(is.finite(weights)),
  all(weights > 0),
  isTRUE(all.equal(probs, weights / sum(weights),
                   tolerance = 1e-8))
)

# 2. Calculate weighted reference statistics
reference_mean <- sum(probs * heights)
reference_sd <- sqrt(sum(probs * (heights - reference_mean)^2))

stopifnot(is.finite(reference_sd), reference_sd > 0)

cat("Weighted mean:", round(reference_mean, 3), "cm\n")
cat("Weighted SD:", round(reference_sd, 3), "cm\n")

# 3. Monte Carlo sampling distributions
set.seed(42)

N <- 10000
sample_sizes <- c(5, 20, 80)

simulated_means <- matrix(NA_real_, nrow = N, ncol = length(sample_sizes))
colnames(simulated_means) <- paste0("n_", sample_sizes)

for (j in seq_along(sample_sizes)) {
  n <- sample_sizes[j]

  for (i in 1:N) {
    simulated_sample <- rnorm(n, mean = reference_mean, sd = reference_sd)
    simulated_means[i, j] <- mean(simulated_sample)
  }
}

# 4. Compare simulated and theoretical results
sim_mean <- colMeans(simulated_means)
sim_se <- apply(simulated_means, 2, sd)
theory_se <- reference_sd / sqrt(sample_sizes)

# Hypothetical difference from the reference mean
delta <- 2
threshold <- reference_mean + delta

# Simulated right-tail probability
sim_tail_prob <- colMeans(simulated_means >= threshold)

# Theoretical right-tail probability
theory_tail_prob <- pnorm(
  threshold,
  mean = reference_mean,
  sd = theory_se,
  lower.tail = FALSE
)

results_table <- data.frame(
  n = sample_sizes,
  Simulated_Mean = round(sim_mean, 3),
  Reference_Mean = round(reference_mean, 3),
  Simulated_SE = round(sim_se, 3),
  Theoretical_SE = round(theory_se, 3),
  SE_Difference_Percent = round(100 * (sim_se - theory_se) / theory_se, 2),
  Simulated_Tail_Prob = round(sim_tail_prob, 4),
  Theoretical_Tail_Prob = round(theory_tail_prob, 4)
)

# Additional Monte Carlo diagnostics
results_table$Exceedance_Count <-
  colSums(simulated_means >= threshold)

results_table$Monte_Carlo_SE <-
  round(sqrt(theory_tail_prob * (1 - theory_tail_prob) / N), 6)

print(results_table, row.names = FALSE)

# Export numerical results
dir.create("question_3/results", recursive = TRUE,
           showWarnings = FALSE)

write.csv(
  results_table,
  "question_3/results/q3_results.csv",
  row.names = FALSE
)

# 5. Plot the sampling distributions
plot_q3 <- function() {
  all_means <- as.vector(simulated_means)
  bin_width <- 0.25

  # Common histogram breaks
  breaks_seq <- seq(
    floor(min(all_means) / bin_width) * bin_width - bin_width,
    ceiling(max(all_means) / bin_width) * bin_width + bin_width,
    by = bin_width
  )

  # Calculate the maximum histogram density for each sample size
  max_densities <- numeric(length(sample_sizes))

  for (j in seq_along(sample_sizes)) {
    h <- hist(simulated_means[, j], breaks = breaks_seq, plot = FALSE)
    max_densities[j] <- max(h$density)
  }

  # Calculate the maximum theoretical densities
  theory_max_densities <- dnorm(
    reference_mean,
    mean = reference_mean,
    sd = theory_se
  )

  # Calculate a common upper y-axis limit
  y_max <- 1.1 * max(max_densities, theory_max_densities)

  # Generate x-coordinates for the right tail
  tail_x <- seq(threshold, max(breaks_seq), length.out = 1000)

  # Save graphical settings
  old_par <- par(no.readonly = TRUE)
  on.exit({
    layout(1)
    par(old_par)
  })

  # Layout for the title, histograms and shared legend
  layout(
    matrix(c(1, 1, 1,
             2, 3, 4,
             5, 5, 5), nrow = 3, byrow = TRUE),
    heights = c(0.6, 5, 1.6)
  )

  # Shared title above the histograms
  par(mar = c(0, 0, 0, 0))
  plot.new()
  plot.window(xlim = c(0, 1), ylim = c(0, 1))

  text(
    0.5, 0.5,
    paste0("Normal null model | N = ", format(N, big.mark = ","), " repetitions"),
    cex = 2.2,
    font = 2
  )

  # Settings for the three histograms
  par(
    mar = c(4.3, 4.8, 6.6, 0.8),
    mgp = c(3.0, 0.7, 0),
    cex.axis = 1.4,
    cex.lab = 1.6,
    font.lab = 2,
    las = 1
  )

  for (j in seq_along(sample_sizes)) {
    n <- sample_sizes[j]
    current_means <- simulated_means[, j]

    # Calculate the theoretical density along the right tail
    tail_y <- dnorm(tail_x, mean = reference_mean, sd = theory_se[j])

    hist(
      current_means,
      breaks = breaks_seq,
      xlim = range(breaks_seq),
      ylim = c(0, y_max),
      probability = TRUE,
      col = "steelblue3",
      border = NA,
      main = "",
      xlab = "Sample Mean (cm)",
      ylab = "Density"
    )

    # Shade the theoretical right-tail area
    polygon(
      x = c(threshold, tail_x, max(breaks_seq)),
      y = c(0, tail_y, 0),
      col = adjustcolor("orange", alpha.f = 0.7),
      border = NA
    )

    # Weighted reference mean
    abline(v = reference_mean, col = "red", lwd = 2)

    # Hypothetical threshold
    abline(v = threshold, col = "darkorange3", lty = 2, lwd = 2)

    # Theoretical normal density
    curve(
      dnorm(x, mean = reference_mean, sd = reference_sd / sqrt(n)),
      add = TRUE,
      col = "black",
      lwd = 2
    )

    # Sample size heading
    mtext(
      paste0("(", letters[j], ") Sample Size = ", n),
      side = 3,
      line = 4.8,
      cex = 1.4,
      font = 2
    )

    # Simulated standard error
    mtext(
      paste0("Simulated SE = ", sprintf("%.3f", sd(current_means)), " cm"),
      side = 3,
      line = 2.8,
      cex = 1.4
    )

    # Theoretical right-tail probability
    mtext(
      paste0("Theoretical tail = ", round(theory_tail_prob[j] * 100, 2), "%"),
      side = 3,
      line = 0.8,
      cex = 1.4,
      col = "darkorange4"
    )
  }

  # Shared legend below the histograms
  par(mar = c(0, 0, 0, 0))
  plot.new()
  plot.window(xlim = c(0, 1), ylim = c(0, 1))

  legend(
    x = 0.5,
    y = 0.5,
    xjust = 0.5,
    yjust = 0.5,
    legend = c(
      "Simulated sample means",
      "Theoretical normal density",
      "Reference mean",
      "Threshold (+2 cm)",
      "Theoretical right tail"
    ),
    horiz = FALSE,
    ncol = 2,
    pch = c(15, NA, NA, NA, 15),
    lty = c(0, 1, 1, 2, 0),
    col = c(
      "steelblue3", "black", "red", "darkorange3",
      adjustcolor("orange", alpha.f = 0.7)
    ),
    lwd = c(0, 2, 2, 2, 0),
    pt.cex = 1.8,
    bty = "n",
    cex = 2.0,
    seg.len = 1.6,
    x.intersp = 0.8,
    y.intersp = 1.3
  )
}


# 6. Export the figure as a vector PDF
dir.create("question_3/figures", recursive = TRUE, showWarnings = FALSE)

pdf(
  "question_3/figures/q3_sampling_distributions.pdf",
  width = 12,
  height = 6,
  useDingbats = FALSE
)

plot_q3()
dev.off()

# Display the plots in interactive sessions
if (interactive()) {
  plot_q3()
}
