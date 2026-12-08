# Fix seed for reproducibility (note: larger N reduces Monte Carlo error)
set.seed(1)

# Observed data & null hypothesis
n <- 22
s <- 10
p <- 0.27

# Expected count under H0
mu <- n * p            # 5.94

Ss <- rbinom(n = 100000, size = n, prob = p)

# Two-sided p-value
possible_counts <- 0:n
# Count the height of each bar
frequencies <- tabulate(Ss + 1, nbins = n + 1)
# Find the bar with the most frequency
mode <- possible_counts[which.max(frequencies)]

right_height <- max(frequencies[possible_counts >= s])
# Appendix B.1 allows two extra draws when matching bar heights in the opposite tail.
left_candidates <- possible_counts[possible_counts < mode & frequencies <= right_height + 2L]
reflect <- max(c(-1, left_candidates))
pval <- mean(Ss >= s) + mean(Ss <= reflect)

# Visualising simulation
counts <- 0:max(Ss, s, ceiling(mu))
tail_colour <- "#245C94"
observed_colour <- "#A23E1B"
expected_colour <- "#334155"
bar_cols <- ifelse(counts <= reflect | counts >= s, tail_colour, "#BAC9D9")

# Width-one bins make the density heights equal to the simulated probabilities.
bins <- hist(Ss, breaks = seq(-0.5, max(counts) + 0.5, by = 1), plot = FALSE)
probability_ticks <- pretty(c(0, bins$density))

# Leave room above the histogram for the title and benchmark.
old_par <- par(mar = c(3.5, 4.1, 3.05, 0.8), mgp = c(2.25, 0.55, 0))
dev.control(displaylist = "enable")


#plotting 
plot(
  bins,
  freq = FALSE,
  col = bar_cols,
  border = "#465568",
  xlim = range(counts) + c(-0.5, 1.5),
  ylim = range(probability_ticks),
  yaxs = "i",
  axes = FALSE,
  main = "",
  xlab = "Cat-owning staff per simulated group",
  ylab = "Simulated groups (%)"
)


axis(1, at = counts, cex.axis = 0.9, tck = -0.022)
axis(2, at = probability_ticks, labels = 100 * probability_ticks,
     las = 1, cex.axis = 0.9, tck = -0.022)

abline(v = s, col = observed_colour, lty = 1, lwd = 1.4)
abline(v = reflect, col = observed_colour, lty = 2, lwd = 1.4)
abline(v = mu, col = expected_colour, lty = 3, lwd = 1.4)


title(main = "Cat ownership under the null model",
      adj = 0,
      line = 1.7,
      cex.main = 1.2,
      font.main = 2
)

mtext(
  sprintf("%s groups of %d  |  UK household benchmark: %.0f%%",
          format(length(Ss), big.mark = ",", scientific = FALSE), n, 100 * p),
  side = 3, 
  adj = 0, 
  line = 0.5, 
  cex = 0.82
)


legend(
  x = s + 0.3, 
  y = par("usr")[4],
  legend = c(sprintf("Both tails (p = %.4f)", pval),
             "Central region",
             sprintf("Observed statistic (%d)", s),
             sprintf("Lower-tail cutoff (%.2f)", reflect),
             sprintf("Null mean (%.2f)", mu)),
  col = c(tail_colour, "#BAC9D9", observed_colour, observed_colour, expected_colour),
  pch = c(15, 15, NA, NA, NA), 
  lty = c(NA, NA, 1, 2, 3),
  lwd = 1.4, 
  bty = "n", 
  cex = min(0.85, 0.15 * par("pin")[1])
)


dev.copy(cairo_pdf, filename = "test.pdf", width = 592 / 72, height = 3.5, pointsize = 12)
dev.off()

par(old_par)
pval
