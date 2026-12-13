pval.discrete <- function(s, x, xd, vis=FALSE, mu=NULL)
{
  ## some checks
  lx <- length(x)
  if(lx != length(xd)) stop("x, xd length mismatch")
  if(any(xd < 0)) stop("density must be positive")
  if(any(diff(x) <= 0)) stop("x must be increasing")
  
  ## Normalize the tallies to proportions. eps allows a two-draw tolerance.
  eps <- 2/sum(xd)
  xd <- xd/sum(xd)
  
  ## calculate mode using "lower reflected density" rule
  mode <- x[which.max(xd)]
  if(s <= mode) {                  ## stat is in left tail
    il <- x <= s                   ## indices of left tail
    ps <- sum(xd[il])              ## left tail pval
    d <- max(xd[il]) + eps         ## max dens for right tail
    ri <- min(which(x >= mode & xd <= d))
    r <- x[ri]                     ## reflected stat value
    pr <- sum(xd[ri:lx])           ## right tail pval
  } else {                         ## stat is in the right tail
    ir <- x >= s                   ## indices of right tail
    ps <- sum(xd[ir])              ## pval in right tail
    d <- max(xd[ir]) + eps         ## max dens for left tail
    ri <- max(which(x <= mode & xd <= d))
    r <- x[ri]                     ## reflected stat value
    pr <- sum(xd[1:ri])            ## left tail pval
  }
  
  ## pval from both tails
  p <- ps + pr
  
  ## Draw the histogram directly from the same proportions used for the p-value.
  if(vis) {
    ran <- range(c(s, r, mu, x[xd > 0]))
    visible <- x >= ran[1] & x <= ran[2]
    in_tail <- x <= min(s, r) | x >= max(s, r)
    bar_cols <- ifelse(in_tail, "#245C94", "#BAC9D9")
    probability_ticks <- pretty(c(0, xd))

    plot(ran + c(-0.5, 1.5), range(probability_ticks), type="n",
         axes=FALSE, yaxs="i", xlab="Cat-owning staff per simulated group",
         ylab="Simulated groups (%)")
    rect(x[visible] - 0.5, 0, x[visible] + 0.5, xd[visible],
         col=bar_cols[visible], border="#465568")
    axis(1, at=x[visible], cex.axis=0.90, tck=-0.022, gap.axis=0.15)
    axis(2, at=probability_ticks, labels=100 * probability_ticks,
         las=1, cex.axis=0.90, tck=-0.022)

    abline(v=c(s, r), lty=1:2, col="#A23E1B", lwd=1.4)
    if(!is.null(mu)) abline(v=mu, lty=3, col="#334155", lwd=1.4)
    # Recalculate legend spacing when the plot is resized or copied to a PDF.
    recordGraphics(
      legend("topright",
             legend=c(sprintf("Both tails (p = %.5f)", p), "Central region",
                      sprintf("Observed count (%d)", s), sprintf("Opposite cutoff (%d)", r),
                      if(!is.null(mu)) sprintf("Null mean (%.2f)", mu)),
             col=c("#245C94", "#BAC9D9", "#A23E1B", "#A23E1B", "#334155"),
             pch=c(15, 15, NA, NA, NA), lty=c(NA, NA, 1, 2, 3),
             lwd=1.4, bty="n", cex=0.92, seg.len=1.5, x.intersp=0.7, y.intersp=1.05),
      list(s=s, r=r, mu=mu, p=p), asNamespace("graphics")
    )
  }

  ## return p-value
  return(p)
} 



monty.bern <- function(s, n, theta=0.8, N=10000, vis=FALSE)
{
  ## sanity checks
  if(!is.numeric(s) || length(s) != 1 || !is.finite(s) || s < 0 || s != floor(s))
    stop("s must be a single non-negative integer")
  if(!is.numeric(n) || length(n) != 1 || !is.finite(n) || n < 1 || n < s || n != floor(n))
    stop("n must be a single positive integer at least as large as s")
  
  ## Simulate N groups. S.dens stores a tally for each count from 0 to n.
  S.dens <- rep(0, n+1)
  for(i in 1:N) {                         ## each MC trial
    Ys <- rbinom(n, 1, theta)             ## one ownership indicator per staff member
    sY <- sum(Ys)                         ## number of owners in this group
    S.dens[sY + 1] <- S.dens[sY + 1] + 1  ## count 0 uses index 1 in R
  }
  
  ## calculate p-value from discrete distribution
  p <- pval.discrete(s, 0:n, S.dens, vis, mu=n * theta)
  
  ## For the Monte Carlo SE, fix the tails using the exact binomial masses.
  mass <- dbinom(0:n, n, theta)
  p_fixed <- sum(S.dens[mass <= mass[s + 1] * (1 + 1e-7)]) / N
  mc_se <- sqrt(p_fixed * (1 - p_fixed) / N)
  return(list(stat=s, n=n, N=N, p=p, mc_se=mc_se))
  
}


set.seed(1)
n <- 22         # staff members
s <- 10         # observed owners
theta <- 0.27   # UK household ownership benchmark
N <- 1000000     # simulated groups

# Match PDF canvas size to LaTeX printed width so figure text matches body font size,
# while preserving the original aspect ratio (~0.425) so LaTeX height stays the same.
fig_w <- 6.2
fig_h <- 2.60
fig_pt <- 11.5

# Use Cairo when available, otherwise fall back to standard R PDF graphics.
pdf_device <- grDevices::pdf

# Display the histogram in RStudio and save a separate copy for this simulation.
if(!interactive()) pdf_device("Q1_Cat_ownership.pdf", width=fig_w, height=fig_h, pointsize=fig_pt)
old_par <- par(mar=c(2.9, 3.8, 2.55, 0.5), mgp=c(1.9, 0.45, 0))
out <- monty.bern(s=s, n=n, theta=theta, N=N, vis=TRUE)
title(main="Cat ownership under the null model", adj=0, line=1.4, cex.main=1.08)
mtext(sprintf("%s groups of %d  |  UK household benchmark: %.0f%%",
              format(N, big.mark=",", scientific=FALSE), n, 100 * theta),
      side=3, adj=0, line=0.32, cex=0.92)
if(interactive()) {
  dev.copy(pdf_device, "Q1_Cat_ownership.pdf", width=fig_w, height=fig_h, pointsize=fig_pt)
  dev.off()
}
par(old_par)
if(!interactive()) invisible(dev.off())

cat(sprintf("Simulated two-sided p-value (%d groups) = %.5f\n", N, out$p))
cat(sprintf("Exact binomial p-value = %.5f\n", binom.test(s, n, p=theta)$p.value))
cat(sprintf("Monte Carlo SE (fixed tails) = %.7f\n", out$mc_se))
