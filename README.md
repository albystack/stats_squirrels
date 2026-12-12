# Statistical Squirrels

Computational Mathematics II (MATH2731) · Exploring Statistics Through Simulation

Han leads Q1 and the introduction, Alberto prepares the shared height data and leads Q2,
Mehdi leads Q3 and Keller leads Q4. The report and working notes are on Overleaf.

## Reproduce the report

Use R from the folder containing this README. To run all four simulations,
write the four PDF figures and check the reported counts and estimates, run

```sh
Rscript --vanilla run_all.R
```

Alternatively open `project-github.Rproj` and run `source("run_all.R")`.
The simulations use base R and the supplied CSVs. No network is needed.
The optional BSDA check runs when installed. The runner checks the same
z-statistic directly in base R in either case. Tested with R 4.6.1.

To repeat the original data preparation and package check, install
`jsonlite`, `foreign` and `BSDA` once (see below), then run
`Rscript --vanilla run_all.R --rebuild`. Generated CSVs and PDFs are replaced.
PDF creation metadata may vary. The console should finish with
"All four analyses passed the report checks."

### Q1 · Cat ownership

```r
source("question_1/Q1.R")
```

This simulates one million groups of 22 people (seed 1). The two tails
are fixed using the binomial masses before simulation, so Monte Carlo noise
cannot change the cutoff. It writes `question_1/Q1_Cat_ownership.pdf` and
the counts and exact benchmark comparisons in `question_1/results/`.
The statistic counts people owning at least one cat. The benchmark is a
[UK household estimate](https://www.cats.org.uk/about-cp/cats-report).
The simulation follows [Gramacy, chapter 1](https://bobby.gramacy.com/hipp0/).

### Q2 · NBA heights and the US reference model

Run these two lines in order. The plot uses the results of the simulation.

```r
source("question_2/R/05_simulate_q2.R")
source("question_2/R/06_plot_q2.R")
```

The script reads `nba_player_heights.csv` and `us_male_heights.csv`. It simulates
10,000 samples of 582 heights from the fitted normal model (seed 27312026).
The NBA mean is 199.55 cm and none of the simulated means reach it.
The one-sided 95% upper bound for the tail probability is about 0.000300.

- `question_2/results/q2_summary.csv` contains the fitted parameters and test results.
- `question_2/results/q2_null_means.csv` contains the 10,000 simulated means.
- `question_2/figures/q2_height_comparison.pdf` is the two-panel report figure.

To reproduce the analytical check after the simulation, install `BSDA` once
with `install.packages("BSDA")` if needed, then run

```r
source("question_2/R/07_analytical_check.R")
```

This writes the one-sided z-statistic (77.21) and the base-10 logarithm of
the tail probability to `question_2/results/q2_analytical_check.csv`.

For the age and country-label checks, run
`source("question_2/R/08_sensitivity.R")`. It writes
`question_2/results/q2_sensitivity.csv` with sample sizes, means and gaps.

### Q3 · Sampling distributions and sample size

```r
source("question_3/R/Q3_Sampling_Distribution.R")
```

Q3 only needs `data/processed/us_male_heights.csv`. It uses the same fitted
normal model as Q2 and simulates 10,000 samples for each of 5, 20 and 80
observations (seed 42). The console table compares simulated and theoretical
standard errors and right-tail probabilities for a mean at least 2 cm above
the reference mean. The probabilities are printed as proportions. For example,
0.0119 for 80 observations is 1.19% in the report.

The figure is saved to `question_3/figures/q3_sampling_distributions.pdf`.

The numeric table and exceedance counts are in `question_3/results/q3_summary.csv`.

### Q4 · USA versus other NBA country labels

```r
source("question_4/R/compare_heights.R")
```

This independent implementation of the group's comparison uses
`data/processed/nba_player_heights.csv`. It simulates 100,000 independent
pairs of normal sample means with equal centres and separate plug-in
standard errors (seed 273104). The observed difference is USA minus other
labels, in centimetres. Both tails count. The summary includes the exact
one-sided 95% binomial upper bound for the two-sided tail probability and
a separate Welch interval. Outputs are `question_4/results/q4_summary.csv`
and `question_4/figures/height_difference_mc.pdf`.

### Optional · Rebuild the shared data from the original files

The raw files are included in `data/raw/`. To regenerate the CSVs before
running the analyses, install any missing packages with
`install.packages(c("jsonlite", "foreign", "BSDA"))` and run

```r
source("question_2/R/02_prepare_nba.R")
source("question_2/R/04_prepare_us_reference.R")
```

These scripts run imports 01 and 03 automatically and download only missing
raw files. They overwrite the processed CSVs. Expect 582 distinct NBA players
from the 2025–26 regular season and 2,690 men aged 20 or older from the
August 2021–August 2023 NHANES survey. See [Q2 data notes](question_2/README.md)
for sources, exclusions and weights.
