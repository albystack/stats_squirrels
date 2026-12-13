# From the repository root: Rscript --vanilla run_all.R [--rebuild]
if (!file.exists("project-github.Rproj")) stop("Run from the repository root.")
# Avoid time-dependent PDF metadata on R versions that support this option.
if ("timestamp" %in% names(pdf.options())) pdf.options(timestamp = FALSE)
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
run("question_2/R/07_analytical_check.R")
run("question_3/R/Q3_Sampling_Distribution.R")
run("question_4/Q4.r")
run("check_results.R")
