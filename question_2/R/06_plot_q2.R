# Question 2: plot the observed heights and simulated sample means

# 1. Read the prepared data and simulation results
nba <- read.csv("data/processed/nba_player_heights.csv")
results <- read.csv("question_2/results/q2_summary.csv")

simulated_means <- read.csv(
  "question_2/results/q2_null_means.csv"
)$mean_height_cm

mu0 <- results$us_mean_cm[1]
sigma0 <- results$us_individual_sd_cm[1]
observed_mean <- results$nba_mean_cm[1]
n <- results$nba_n[1]
mean_sd <- results$theoretical_mean_sd_cm[1]

# Check that the figure uses matching data and results
stopifnot(
  nrow(results) == 1,
  nrow(nba) == n,
  abs(mean(nba$height_cm) - observed_mean) < 1e-8,
  length(simulated_means) == results$simulations[1],
  abs(mean(simulated_means) - results$simulated_mean_cm[1]) < 1e-8,
  abs(sd(simulated_means) - results$simulated_sd_cm[1]) < 1e-8,
  abs(mean_sd - sigma0 / sqrt(n)) < 1e-8
)

# 2. Use the same colours for the benchmark and the observed players in both panels.
us <- "#00756F"
blue <- "#274FA4"
ink <- "#182E43"
grid_col <- "#E2E8ED"
output_file <- "question_2/figures/q2_height_comparison.pdf"
dir.create(dirname(output_file), recursive = TRUE, showWarnings = FALSE)
if ("timestamp" %in% names(pdf.options())) pdf.options(timestamp = FALSE)
pdf(output_file, width = 6.4, height = 3.65, pointsize = 11,
    family = "Helvetica", useDingbats = FALSE, bg = "white")
par(mfrow = c(2, 1), mar = c(1.85, 3.6, 1.8, 0.8), las = 1,
    mgp = c(2.6, 0.4, 0), tcl = -0.2, xaxs = "i", yaxs = "i",
    cex.axis = 0.87, col.axis = ink, col.lab = ink, fg = ink, lend = "butt")

panel <- function(x_range, ticks, y_ticks, title, unit) {
  plot.new()
  plot.window(xlim = x_range, ylim = c(0, max(y_ticks) * 1.10))
  abline(h = y_ticks[-1], col = grid_col, lwd = 0.75)
  axis(1, at = ticks, col = "#8191A1")
  axis(2, at = y_ticks, lwd = 0, lwd.ticks = 0)
  mtext("Density", side = 2, line = 2.35, las = 0, cex = 0.92, col = ink)
  mtext(title, side = 3, line = 0.45, adj = 0, font = 2, col = ink, cex = 1.04)
  mtext(unit, side = 3, line = 0.45, adj = 1, col = ink, cex = 0.91)
}

# 3. Use one bin per listed inch, centred on the reported height.
bins <- seq(min(nba$height_inches) - 0.5, max(nba$height_inches) + 0.5) * 2.54
h <- hist(nba$height_cm, breaks = bins, plot = FALSE)
panel(c(143, 231), seq(150, 230, 10), seq(0, 0.06, 0.02),
      "(a) Individual heights", "Height (cm)")
x <- seq(143, 231, length.out = 600)
y <- dnorm(x, mu0, sigma0)
polygon(c(x, rev(x)), c(y, rep(0, length(x))), col = "#C2E7E1", border = NA)
rect(head(bins, -1), 0, tail(bins, -1), h$density,
     col = adjustcolor("#628DDB", 0.66), border = "white", lwd = 0.5)
lines(x, y, col = us, lwd = 2)
segments(c(mu0, observed_mean), 0, c(mu0, observed_mean), 0.061,
         col = c(us, blue), lty = 2, lwd = 1.6)
text(145, 0.050, sprintf("US model\n%.2f cm", mu0), adj = 0, col = us, font = 2)
text(230, 0.050, sprintf("NBA players\n%.2f cm", observed_mean), adj = 1,
     col = blue, font = 2)

# 4. Show the null distribution and observed mean on a single linear scale.
panel(c(171.5, 202), seq(175, 200, 5), seq(0, 1.2, 0.4),
      sprintf("(b) Sample means (n = %d)", n), "Mean height (cm)")
h0 <- hist(simulated_means, breaks = 30, plot = FALSE)
rect(head(h0$breaks, -1), 0, tail(h0$breaks, -1), h0$density,
     col = "#81CDC3", border = NA)
curve(dnorm(x, mu0, mean_sd), add = TRUE, n = 1501, col = us, lwd = 1.35)
segments(observed_mean, 0, observed_mean, 1.22, col = blue, lwd = 2, lty = 2)
text(mu0 + 1.05, 1.065, sprintf("US mean  %.2f cm", mu0), col = us, adj = 0, font = 2)
text(observed_mean - 0.5, 1.065, sprintf("NBA mean  %.2f cm", observed_mean),
     col = blue, adj = 1, font = 2)
segments(mu0, 0, mu0, 1.24, col = us, lwd = 1.1, lty = 2)

# Use the unrounded values for the length and label of the gap.
mid <- (mu0 + observed_mean) / 2
gap <- sprintf("%.2f cm", observed_mean - mu0)
pad <- strwidth(gap, font = 2, cex = 1.07) / 2 + 0.5
arrows(c(mid - pad, mid + pad), 0.62, c(mu0, observed_mean), 0.62,
       length = 0.065, angle = 30, lwd = 1.2, col = ink)
text(mid, 0.62, gap, font = 2, col = ink, cex = 1.07)
text(mid, 0.215, sprintf("%d of %s simulated means reached the NBA mean",
     results$exceedances, format(length(simulated_means), big.mark = ",")),
     cex = 0.96, col = ink)
invisible(dev.off())
cat("Figure saved to", output_file, "\n")
