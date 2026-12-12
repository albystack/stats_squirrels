# From the repository root: Rscript --vanilla run_all.R [--rebuild]
stopifnot(file.exists("project-github.Rproj"))
run <- function(path) {
  message("\n", path)
  source(path, local = new.env(parent = globalenv()))
}
if ("--rebuild" %in% commandArgs(trailingOnly = TRUE)) {
  stopifnot(requireNamespace("jsonlite", quietly = TRUE),
            requireNamespace("foreign", quietly = TRUE))
  run("question_2/R/02_prepare_nba.R")
  run("question_2/R/04_prepare_us_reference.R")
}
run("question_1/Q1.R")
run("question_2/R/05_simulate_q2.R")
run("question_2/R/06_plot_q2.R")
run("question_2/R/08_sensitivity.R")
if (requireNamespace("BSDA", quietly = TRUE)) {
  run("question_2/R/07_analytical_check.R")
} else {
  message("Optional BSDA check skipped. Checking the same z-statistic directly.")
}
run("question_3/R/Q3_Sampling_Distribution.R")
run("question_4/R/compare_heights.R")
run("check_results.R")
