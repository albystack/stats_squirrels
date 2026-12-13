pval.discrete <- function(s, x, xd, vis=FALSE, mu=NULL, mass=xd)
{
  if(length(x) != length(xd) || length(x) != length(mass))
    stop("x, xd and mass must have the same length")
  if(any(!is.finite(xd)) || any(xd < 0) || sum(xd) <= 0)
    stop("tallies must be non-negative with a positive total")
  if(any(!is.finite(mass)) || any(mass < 0) || sum(mass) <= 0)
    stop("null masses must be non-negative with a positive total")
  if(any(diff(x) <= 0) || length(s) != 1 || !s %in% x)
    stop("x must be increasing and contain the observed count")

  ## Use the null masses to fix the tails, including numerical ties.
  ## The simulation estimates the probability of this same set of counts.
  in_tail <- mass <= mass[x == s] * (1 + 1e-7)
  p <- sum(xd[in_tail]) / sum(xd)
  xd <- xd / sum(xd)

  if(vis) {
    ## A very extreme observation may have no opposite-tail cutoff.
    mode <- x[which.max(mass)]
    opposite <- if(s < mode) x[in_tail & x > mode] else x[in_tail & x < mode]
    if(all(in_tail)) opposite <- numeric(0)
    r <- if(length(opposite)) opposite[which.min(abs(opposite - mode))] else numeric(0)
    ran <- range(c(s, r, mu, x[xd > 0]))
    visible <- x >= ran[1] & x <= ran[2]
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

    abline(v=c(s, r), lty=seq_along(c(s, r)), col="#A23E1B", lwd=1.4)
    if(!is.null(mu)) abline(v=mu, lty=3, col="#334155", lwd=1.4)
    # Recalculate legend spacing when the plot is resized or copied to a PDF.
    recordGraphics(
      legend("topright",
             legend=c(sprintf(if(length(r)) "Both tails (p = %.5f)" else "Extreme outcomes (p = %.5f)", p),
                      "Central region",
                      sprintf("Observed count (%d)", s),
                      if(length(r)) sprintf("Opposite cutoff (%d)", r),
                      if(!is.null(mu)) sprintf("Null mean (%.2f)", mu)),
             col=c("#245C94", "#BAC9D9", "#A23E1B", if(length(r)) "#A23E1B", "#334155"),
             pch=c(15, 15, NA, NA, NA), lty=c(NA, NA, 1, if(length(r)) 2, 3),
             lwd=1.4, bty="n", cex=0.92, seg.len=1.5, x.intersp=0.7, y.intersp=1.05),
      list(s=s, r=r, mu=mu, p=p), asNamespace("graphics")
    )
  }

  ## return p-value
  return(p)
} 



monty.bern <- function(s, n, theta=0.8, N=1000000, vis=FALSE)
{
  ## sanity checks
  if(!is.numeric(s) || length(s) != 1 || !is.finite(s) || s < 0 || s != floor(s))
    stop("s must be a single non-negative integer")
  if(!is.numeric(n) || length(n) != 1 || !is.finite(n) || n < 1 || n < s || n != floor(n))
    stop("n must be a single positive integer at least as large as s")
  if(!is.numeric(theta) || length(theta) != 1 || !is.finite(theta) || theta < 0 || theta > 1)
    stop("theta must be a probability between 0 and 1")
  if(!is.numeric(N) || length(N) != 1 || !is.finite(N) || N < 1 || N != floor(N))
    stop("N must be a single positive integer")

  ## Simulate N groups. S.dens stores a tally for each count from 0 to n.
  S.dens <- rep(0, n+1)
  for(i in 1:N) {                         ## each MC trial
    Ys <- rbinom(n, 1, theta)             ## one ownership indicator per staff member
    sY <- sum(Ys)                         ## number of owners in this group
    S.dens[sY + 1] <- S.dens[sY + 1] + 1  ## count 0 uses index 1 in R
  }
  
  ## calculate p-value from discrete distribution
  mass <- dbinom(0:n, n, theta)
  p <- pval.discrete(s, 0:n, S.dens, vis, mu=n * theta, mass=mass)
  mc_se <- sqrt(p * (1 - p) / N)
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

# Use the standard R PDF device for consistent export without Cairo.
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

# Sensitivity analysis
for (p in c(0.26, 0.27, 0.28)) {
  cat(sprintf("Benchmark %.0f%%: exact p-value = %.5f\n",
              p * 100, binom.test(s, n, p = p)$p.value))
}
