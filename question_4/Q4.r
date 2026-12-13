# Run from the repository root. Use the heights already converted to centimetres in Question 2.
nba <- read.csv("data/processed/nba_player_heights.csv")
stopifnot(!anyNA(nba$country), all(nzchar(nba$country)),
          all(is.finite(nba$height_cm)))

y <- nba$height_cm[nba$country == "USA"]
x <- nba$height_cm[nba$country != "USA"]

ny <- length(y);  nx <- length(x)
cat("USA:", ny, " International:", nx, "\n")

ybar <- mean(y);  xbar <- mean(x)
s2y  <- var(y);   s2x  <- var(x)

cat(sprintf("USA: mean %.2f cm, SD %.2f cm\n", ybar, sqrt(s2y)))
cat(sprintf("International: mean %.2f cm, SD %.2f cm\n", xbar, sqrt(s2x)))

muhat.d <- ybar - xbar  # USA minus international
cat("Observed difference (cm):", round(muhat.d, 3), "\n")

# Simulate under equal means, allowing different group variances.
set.seed(67)
N  <- 100000
mu <- 200.66  # Common mean in cm. It cancels in the difference.

sigma2ys <- (ny - 1)*s2y / rchisq(N, ny - 1)    # USA var
sigma2xs <- (nx - 1)*s2x / rchisq(N, nx - 1)    # INT var
Muhat.ds <- rnorm(N, mu, sqrt(sigma2ys/ny)) -   # simulated USA sample mean
            rnorm(N, mu, sqrt(sigma2xs/nx))     # minus simulated International mean

# Two-sided Monte Carlo estimate and one-sided 95% upper confidence bound
n_extreme <- sum(abs(Muhat.ds) >= abs(muhat.d))
pval.mc   <- (1 + n_extreme) / (N + 1)
p_upper   <- if (n_extreme == N) 1 else qbeta(0.95, n_extreme + 1, N - n_extreme)

cat("Simulated draws as extreme as observed:", n_extreme, "out of", format(N, scientific = FALSE), "\n")
cat("Monte Carlo p-value (plus-one estimate):", format(pval.mc, scientific = FALSE), "\n")
cat("95% Monte Carlo upper confidence bound:", p_upper, "\n")

# Include both the observed difference and its reflection on the x-axis.
h   <- hist(Muhat.ds, breaks = 50, plot = FALSE)
lim <- ceiling(max(abs(c(muhat.d, range(Muhat.ds)))))

plot_q4 <- function() {
  plot(h, main = "", col = "grey85", border = "white",
       xlim = c(-lim, lim), ylim = c(0, max(h$counts) * 1.25),
       xlab = "Difference in mean height (USA minus international, cm)",
       xaxt = "n", las = 1)
  axis(1, at = seq(-lim, lim, by = 1))
  abline(v = c(muhat.d, -muhat.d), lty = 1:2, col = 2, lwd = 2)
  legend("top", c(paste0("observed (", round(muhat.d, 2), " cm)"), "reflection"),
         col = 2, lty = 1:2, lwd = 2, bty = "n", horiz = TRUE)
}

dir.create("question_4/figures", showWarnings = FALSE)
pdf("question_4/figures/fig4_nba_height_difference.pdf",
    width = 7.2, height = 3.9, pointsize = 12, bg = "white")
tryCatch({
  par(mar = c(4.3, 5.2, 0.6, 0.8), mgp = c(3.1, 0.8, 0))
  plot_q4()
}, finally = dev.off())

if (interactive()) plot_q4()
