# Independent reconstruction from the group's country-label comparison.
# This is a new simulation, not Keller's original script or random stream.
nba <- read.csv("data/processed/nba_player_heights.csv")
stopifnot(!anyDuplicated(nba$player_id), all(is.finite(nba$height_cm)),
          !anyNA(nba$country), all(nzchar(trimws(nba$country))))
usa <- nba$country == "USA"
x <- nba$height_cm[usa]
y <- nba$height_cm[!usa]
nx <- length(x)
ny <- length(y)
stopifnot(nx > 1, ny > 1)
d <- mean(x) - mean(y)
sx <- sd(x)
sy <- sd(y)
se <- sqrt(sx^2 / nx + sy^2 / ny)

# Independent Gaussian sample means under the null of equal means.
# The common centre cancels in the difference. Treat group SDs as fixed.
seed <- 273104L
B <- 100000L
set.seed(seed)
xbar <- rnorm(B, mean = 0, sd = sx / sqrt(nx))
ybar <- rnorm(B, mean = 0, sd = sy / sqrt(ny))
diffs <- xbar - ybar
hits <- sum(abs(diffs) >= abs(d))
upper <- if (hits == B) 1 else qbeta(0.95, hits + 1, B - hits)
# Welch's procedure accounts for estimated rather than known variances.
welch <- t.test(x, y, var.equal = FALSE)
summary_q4 <- data.frame(
  n_usa = nx, n_other = ny, mean_usa_cm = mean(x), mean_other_cm = mean(y),
  sd_usa_cm = sx, sd_other_cm = sy, gap_cm = d, se_cm = se,
  seed = seed, simulations = B, null_mean_cm = mean(diffs), null_sd_cm = sd(diffs),
  exceedances = hits, mc_upper_95 = upper,
  gaussian_p = 2 * pnorm(-abs(d) / se), welch_p = welch$p.value,
  ci_low_cm = welch$conf.int[1], ci_high_cm = welch$conf.int[2])
print(summary_q4)
dir.create("question_4/results", recursive = TRUE, showWarnings = FALSE)
dir.create("question_4/figures", recursive = TRUE, showWarnings = FALSE)
write.csv(summary_q4, "question_4/results/q4_summary.csv", row.names = FALSE)

ink <- "#253247"
teal <- "#147D85"
rust <- "#9B411C"
pdf("question_4/figures/height_difference_mc.pdf", width = 6.35, height = 2.9,
    pointsize = 11, useDingbats = FALSE, bg = "white")
par(mar = c(3.1, 3.4, 0.6, 0.6), mgp = c(1.9, 0.45, 0),
    tcl = -0.22, bty = "l", xaxs = "i", yaxs = "i", las = 1,
    col.axis = ink, col.lab = ink, fg = ink)
limit <- ceiling(max(abs(c(d, diffs)))) + 0.5
h <- hist(diffs, breaks = seq(-limit, limit, by = 0.1), plot = FALSE)
peak <- max(h$density, dnorm(0, 0, se))
plot(h, freq = FALSE, xlim = c(-limit, limit), ylim = c(0, peak * 1.18),
     col = "#8DC4C5", border = "white", main = "", ylab = "Density",
     xlab = "Difference in mean height (USA minus other labels, cm)")
curve(dnorm(x, 0, se), add = TRUE, n = 501, col = ink, lwd = 2)
abline(v = c(d, -d), lty = c(1, 2), lwd = 1.8, col = rust)
text(d + 0.25, peak * 0.99, sprintf("Observed\n%.2f cm", d), adj = c(0, 0.5),
     col = rust, font = 2)
text(-d - 0.25, peak * 0.99, sprintf("Opposite cutoff\n+%.2f cm", -d),
     adj = c(1, 0.5), col = rust, font = 2)
legend(1.55, peak * 0.62, legend = c("Simulated", "Normal model"),
       col = c(teal, ink), pch = c(15, NA), lty = c(0, 1), lwd = 2,
       bty = "n", cex = 0.94, seg.len = 1.25)
invisible(dev.off())
