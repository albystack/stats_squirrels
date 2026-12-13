# Cat ownership. Bernoulli simulation adapted from Gramacy, Monty the Null
# Hippopotamus, ch. 1 (https://bobby.gramacy.com/hipp0/).
# Run from the project root. Keep the original seed and order of draws.
set.seed(1)
n <- 22L
s <- 10L
theta <- 0.27
N <- 1000000L
k <- 0:n

# Order outcomes by exact null mass before simulating. Estimating the
# cutoff from the same draws can change the lower tail when masses are close.
mass <- dbinom(k, n, theta)
extreme <- mass <= mass[s + 1L] * (1 + 1e-7)  # tie tolerance as in binom.test
lower <- max(k[extreme & k < n * theta])
stopifnot(identical(extreme, k <= lower | k >= s))

counts <- integer(n + 1L)
for (i in seq_len(N)) {
  owners <- sum(rbinom(n, 1, theta))
  counts[owners + 1L] <- counts[owners + 1L] + 1L
}
freq <- counts / N
p_hat <- sum(freq[extreme])
mc_se <- sqrt(p_hat * (1 - p_hat) / N)
rates <- c(0.24, 0.26, theta, 0.28)
exact <- vapply(rates, function(rate) binom.test(s, n, p = rate)$p.value, numeric(1))
stopifnot(sum(counts) == N, abs(sum(mass[extreme]) - exact[rates == theta]) < 1e-12)
cat("Q1: simulated p =", p_hat, " MC SE =", mc_se, "\n")
print(data.frame(rate = rates, exact_p = exact))
dir.create("question_1/results", showWarnings = FALSE)
write.csv(data.frame(owners = k, mass, extreme, draws = counts),
          "question_1/results/counts.csv", row.names = FALSE)
write.csv(data.frame(rate = rates, exact_p = exact),
          "question_1/results/sensitivity.csv", row.names = FALSE)

# Base PDF also works on Macs without Cairo/XQuartz.
pdf("question_1/Q1_Cat_ownership.pdf", width = 6.35, height = 2.65,
    pointsize = 11, useDingbats = FALSE, bg = "white")
par(mar = c(3, 3.7, 0.5, 0.5), mgp = c(1.9, 0.5, 0), tcl = -0.2,
    las = 1, bty = "l", xaxs = "i", yaxs = "i", col.axis = "#253247")
plot(0, type = "n", xlim = c(-0.6, n + 0.6), ylim = c(0, 21),
     xaxt = "n", xlab = "Cat owners among 22 staff", ylab = "Simulated groups (%)")
axis(1, at = seq(0, n, 2))
rect(k - 0.46, 0, k + 0.46, 100 * freq, border = NA,
     col = ifelse(extreme, "#335EB5", "#ACCBDF"))
abline(v = c(s, lower, n * theta), lty = c(1, 2, 3), lwd = 1.6,
       col = c("#9B411C", "#9B411C", "#253247"))
legend("topright", bty = "n", cex = 0.96,
       legend = c("Two-sided tails", "Other outcomes", "Observed count (10)",
                  "Lower cutoff (1)", "Expected count (5.94)"),
       pch = c(15, 15, NA, NA, NA), lty = c(0, 0, 1, 2, 3), lwd = 1.6,
       col = c("#335EB5", "#ACCBDF", "#9B411C", "#9B411C", "#253247"))
invisible(dev.off())
