# Check the reported counts and selected independent theoretical identities.
cats <- read.csv("question_1/results/counts.csv")
rates <- read.csv("question_1/results/sensitivity.csv")
q2 <- read.csv("question_2/results/q2_summary.csv")
restricted <- read.csv("question_2/results/q2_sensitivity.csv")
q3 <- read.csv("question_3/results/q3_summary.csv")
q4 <- read.csv("question_4/results/q4_summary.csv")
stopifnot(
  sum(cats$draws) == 1e6, sum(cats$draws[cats$extreme]) == 57768,
  identical(cats$extreme, cats$owners <= 1 | cats$owners >= 10),
  all(round(rates$exact_p, 5) == c(.02483, .04972, .05749, .09310)),
  round(read.csv("question_2/results/q2_analytical_check.csv")$z_statistic, 2) == 77.21,
  q2$nba_n == 582, q2$us_reference_n == 2690, q2$exceedances == 0,
  round(q2$height_gap_cm / q2$theoretical_mean_sd_cm, 2) == 77.21,
  abs(q2$mc_upper_95 + expm1(log(.05) / q2$simulations)) < 1e-12,
  all(round(restricted$gap_cm, 2) == c(24.49, 23.32, 21.91)),
  all(q3$Exceedances == c(2791, 1205, 119)),
  all(q3$Theoretical_SE == round(q2$us_individual_sd_cm / sqrt(q3$n), 3)),
  all(q3$Simulated_SE == c(3.421, 1.722, 0.860)),
  q4$seed == 67, q4$simulations == 100000, q4$n_usa == 440, q4$n_other == 142, round(q4$gap_cm, 2) == -6.13,
  abs((q4$n_usa*q4$mean_usa_cm + q4$n_other*q4$mean_other_cm) / q2$nba_n -
      q2$nba_mean_cm) < 1e-9,
  abs(q4$null_sd_cm / q4$se_cm - 1) < .02, q4$exceedances == 0,
  abs(q4$mc_upper_95 + expm1(log(.05) / q4$simulations)) < 1e-12,
  round(q4$ci_low_cm, 2) == -7.64, round(q4$ci_high_cm, 2) == -4.62
)
figures <- c("question_1/Q1_Cat_ownership.pdf", "question_2/figures/q2_height_comparison.pdf",
             "question_3/figures/q3_sampling_distributions.pdf", "question_4/figures/height_difference_mc.pdf")
stopifnot(all(file.size(figures) > 1000))
message("All four analyses passed the report checks.")
