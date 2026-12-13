# player heights ripped from Alfredo's JSON
heights <- c(67, 71, 72, 73, 74, 75, 76, 77, 78, 79, 80, 81, 82, 83, 84, 85, 86, 87, 88)
n_usa   <- c( 0,  2, 14, 16, 30, 29, 49, 63, 56, 45, 39, 41, 23, 13, 10,  8,  2,  0,  0)
n_intl  <- c( 1,  1,  0,  1,  0,  2, 11,  7, 10, 21, 24,  8, 15, 19, 13,  5,  1,  2,  1)

y <- rep(heights, n_usa)    # USA players
x <- rep(heights, n_intl)   # International players

ny <- length(y);  nx <- length(x)
cat("USA:", ny, " International:", nx, "\n")                     # 440 and 142

ybar <- mean(y);  xbar <- mean(x)
s2y  <- var(y);   s2x  <- var(x)

muhat.d <- ybar - xbar                                           # observed difference
cat("Observed difference (inches):", round(muhat.d, 3), "\n")    

#start simulation test
set.seed(67)
N  <- 100000
mu <- 79                                   # i like primes

sigma2ys <- (ny - 1)*s2y / rchisq(N, ny - 1)    # USA var
sigma2xs <- (nx - 1)*s2x / rchisq(N, nx - 1)    # INT var
Muhat.ds <- rnorm(N, mu, sqrt(sigma2ys/ny)) -   # simulated USA sample mean
            rnorm(N, mu, sqrt(sigma2xs/nx))     # minus simulated International mean

# p-value
n_extreme <- sum(abs(Muhat.ds) >= abs(muhat.d))
pval.mc   <- (1 + n_extreme) / (N + 1)          # add 1 to avoid being exactly 0

cat("Simulated draws as extreme as observed:", n_extreme, "out of", N, "\n")
cat("Monte Carlo p-value:", format(pval.mc, scientific = FALSE), "\n")

# plot data
h   <- hist(Muhat.ds, breaks = 50, plot = FALSE)
lim <- ceiling(max(abs(c(muhat.d, range(Muhat.ds)))))            # added so graph extends to +-3 so muthat is visable

plot(h, main = "", col = "grey85", border = "white",
     xlim = c(-lim, lim), ylim = c(0, max(h$counts) * 1.25),
     xlab = "Simulated difference in means (USA minus International, inches)",
     xaxt = "n")
axis(1, at = seq(-lim, lim, by = 1))
abline(v = c(muhat.d, -muhat.d), lty = 1:2, col = 2, lwd = 2)
legend("top", c(paste0("observed (", round(muhat.d, 2), ")"), "reflection"),
       col = 2, lty = 1:2, lwd = 2, bty = "n", horiz = TRUE)