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

# 2. Set colours and create the output folder
nba_col <- "#335EB5"
us_col <- "#147D85"
ink <- "#253247"

dir.create(
  "question_2/figures",
  recursive = TRUE,
  showWarnings = FALSE
)

output_file <- "question_2/figures/q2_height_comparison.pdf"

# 3. Plot at approximately the final report width so the labels stay legible.
# Omit the creation time where supported so repeated exports are identical.
if ("timestamp" %in% names(pdf.options())) pdf.options(timestamp = FALSE)
pdf(output_file, width = 6.4, height = 3.3, family = "Helvetica",
    pointsize = 11, useDingbats = FALSE, bg = "white")
par(mfrow = c(1, 2), mar = c(3.1, 3.5, 4.1, 0.65),
    mgp = c(1.85, 0.4, 0), tcl = -0.22, las = 1, bty = "l",
    xaxs = "i", yaxs = "i", cex.axis = 0.9, cex.lab = 1,
    col.axis = ink, col.lab = ink, fg = ink)

# The keys sit above the data so they cannot obscure either density.
panel_key <- function(title, entries, colours) {
  mtext(title, side = 3, line = 2.65, font = 2, adj = 0, col = ink, cex = 1.08)
  limits <- par("usr")
  legend(limits[1], limits[4] + 2.65 * par("csi") * diff(limits[3:4]) / par("pin")[2],
         legend = entries, pch = c(15, NA), lty = c(0, 1), lwd = c(1, 2),
         col = colours, text.col = ink, seg.len = 1.25, x.intersp = 0.55,
         y.intersp = 1, cex = 1, bty = "n", xpd = NA)
}

# 4. Individual NBA heights versus the fitted reference density.
height_range <- range(nba$height_cm, mu0 + c(-4, 4) * sigma0)
height_breaks <- seq(floor(height_range[1] / 5) * 5,
                     ceiling(height_range[2] / 5) * 5, by = 5)
h <- hist(nba$height_cm, breaks = height_breaks, plot = FALSE)
peak <- max(h$density, dnorm(mu0, mu0, sigma0))

plot(h, freq = FALSE, col = adjustcolor(nba_col, alpha.f = 0.3),
     border = nba_col, ylim = c(0, peak * 1.19), main = "",
     xlab = "Height (cm)", ylab = "Density", xaxt = "n")
axis(1, at = seq(140, 220, 20))
curve(dnorm(x, mu0, sigma0), add = TRUE, col = us_col, lwd = 2)
segments(c(mu0, observed_mean), 0, c(mu0, observed_mean), peak * 1.1,
         col = c(us_col, nba_col), lty = 2, lwd = 1.6)
panel_key("(a) Individual heights",
          c(sprintf("NBA players (%.2f cm)", observed_mean),
            sprintf("US model (%.2f cm)", mu0)), c(nba_col, us_col))

# 5. Zoom in on the simulated means and overlay their exact null density.
h_mean <- hist(simulated_means, breaks = 35, plot = FALSE)
peak_mean <- max(h_mean$density, dnorm(mu0, mu0, mean_sd))
zoom <- range(h_mean$breaks, mu0 + c(-4.5, 4.5) * mean_sd)
plot(h_mean, freq = FALSE, col = adjustcolor(us_col, alpha.f = 0.5),
     border = "white", xlim = zoom, ylim = c(0, peak_mean * 1.56),
     main = "", xlab = "Sample mean (cm)", ylab = "Density", xaxt = "n", yaxt = "n")
axis(2, at = seq(0, 1.2, 0.4))
axis(1, at = pretty(zoom, n = 3))
curve(dnorm(x, mu0, mean_sd), add = TRUE, col = ink, lwd = 2)
segments(mu0, 0, mu0, peak_mean * 1.06, col = us_col, lty = 2, lwd = 1.6)
panel_key(sprintf("(b) Sample means (n = %d)", n),
          c("Simulated means", "Normal prediction"), c(us_col, ink))

# The inset has its own linear scale. Its shaded span is the zoomed x-axis.
full <- range(zoom, observed_mean)
inset_x <- function(value) {
  zoom[1] + diff(zoom) * (0.04 + 0.92 * (value - full[1]) / diff(full))
}
y <- peak_mean * 1.21
segments(inset_x(full[1]), y, inset_x(full[2]), y, col = ink, lwd = 1.2)
rect(inset_x(zoom[1]), y * 0.955, inset_x(zoom[2]), y * 1.045,
     col = "#B1D9DA", border = NA)
points(inset_x(c(mu0, observed_mean)), rep(y, 2), pch = 16,
       col = c(us_col, nba_col), cex = 0.9)
text(inset_x(full[1]), y * 1.15, sprintf("US %.2f", mu0),
     adj = 0, col = us_col, cex = 0.95, font = 2)
text(inset_x(full[2]), y * 1.15, sprintf("NBA %.2f cm", observed_mean),
     adj = 1, col = nba_col, cex = 0.95, font = 2)

dev.off()
cat("Figure saved to:", output_file, "\n")
