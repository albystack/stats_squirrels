# Q4. Keller Ruddock's two-sample simulation, adapted from Gramacy, section 5.2.
# Difference in listed heights, USA minus other country labels, in cm.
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

# Keep the order of the original seed-67 variance and sample-mean draws.
# The same null mean appears twice and cancels, so we use zero.
seed <- 67L
B <- 100000L
set.seed(seed)
vx <- (nx - 1) * var(x) / rchisq(B, nx - 1)
vy <- (ny - 1) * var(y) / rchisq(B, ny - 1)
diffs <- rnorm(B, 0, sqrt(vx / nx)) - rnorm(B, 0, sqrt(vy / ny))
hits <- sum(abs(diffs) >= abs(d))
upper <- if (hits == B) 1 else qbeta(0.95, hits + 1, B - hits)
# Independent analytical comparison using Welch's unequal-variance interval.
welch <- t.test(x, y, var.equal = FALSE)
summary_q4 <- data.frame(
  n_usa = nx, n_other = ny, mean_usa_cm = mean(x), mean_other_cm = mean(y),
  sd_usa_cm = sx, sd_other_cm = sy, gap_cm = d, se_cm = se,
  seed = seed, simulations = B, null_mean_cm = mean(diffs), null_sd_cm = sd(diffs),
  exceedances = hits, mc_upper_95 = upper,
  plus_one = (1 + hits) / (B + 1), welch_p = welch$p.value,
  ci_low_cm = welch$conf.int[1], ci_high_cm = welch$conf.int[2])
print(summary_q4)
dir.create("question_4/results", recursive = TRUE, showWarnings = FALSE)
dir.create("question_4/figures", recursive = TRUE, showWarnings = FALSE)
write.csv(summary_q4, "question_4/results/q4_summary.csv", row.names = FALSE)

ink <- "#253247"
rust <- "#9B411C"
pdf("question_4/figures/height_difference_mc.pdf", width = 6.35, height = 2.9,
    pointsize = 11, useDingbats = FALSE, bg = "white")
par(mar = c(3.1, 3.4, 0.6, 0.6), mgp = c(1.9, 0.45, 0),
    tcl = -0.22, bty = "l", xaxs = "i", yaxs = "i", las = 1,
    col.axis = ink, col.lab = ink, fg = ink)
limit <- ceiling(max(abs(c(d, diffs)))) + 0.5
h <- hist(diffs, breaks = seq(-limit, limit, by = 0.1), plot = FALSE)
peak <- max(h$density)
plot(h, freq = FALSE, xlim = c(-limit, limit), ylim = c(0, peak * 1.18),
     col = "#40888C", border = NA, main = "", ylab = "Density",
     xlab = "Difference in mean height (USA minus other labels, cm)")
abline(v = c(d, -d), lty = c(1, 2), lwd = 1.8, col = rust)
text(d + 0.25, peak * 0.99, sprintf("Observed\n%.2f cm", d), adj = c(0, 0.5),
     col = rust, font = 2)
text(-d - 0.25, peak * 0.99, sprintf("Opposite cutoff\n+%.2f cm", -d),
     adj = c(1, 0.5), col = rust, font = 2)
invisible(dev.off())
