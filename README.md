# Statistical Squirrels · Exploring statistics through simulation

Computational Mathematics II · Durham University

Hanwen You led Q1, Alberto Rescigno prepared the shared data and led Q2,
Mohammad Naghshine led Q3 and Keller Ruddock led Q4.

## Reproduce the report

From the repository root, run

    Rscript --vanilla run_all.R --rebuild

The full run starts from the files in `data/raw/`, rebuilds the processed
CSVs, runs the four analyses and checks the results. No download is needed
when the raw files are present. Install any missing packages in R with
`install.packages(c("jsonlite", "foreign"))`. If BSDA is installed, Q2 also
compares its z statistic with `BSDA::z.test`.

To use the supplied processed CSVs with base R, run

    Rscript --vanilla run_all.R

Both commands regenerate the result tables and figures, then run
[`check_results.R`](check_results.R). A successful run ends with
`All four analyses passed the report checks.` The tables are in each
question's `results/` directory. See the [data notes](question_2/README.md)
for sources, weighting, exclusions and age restrictions.

Tested with R 4.6.1, jsonlite 2.0.0, foreign 0.8-91 and BSDA 1.2.2.

## Figures

| Question | Input and method | Output PDF |
|---|---|---|
| 1 | 10 of 22 staff, 27% UK household benchmark, seed 1. Exact mass ordering and a million simulated groups. | [Q1_Cat_ownership.pdf](question_1/Q1_Cat_ownership.pdf) |
| 2 | Gaussian model fitted to weighted NHANES heights, seed 27312026. | [q2_height_comparison.pdf](question_2/figures/q2_height_comparison.pdf) |
| 3 | Same model, seed 42, sample sizes 5, 20 and 80. | [q3_sampling_distributions.pdf](question_3/figures/q3_sampling_distributions.pdf) |
| 4 | NBA country labels, USA minus all other labels in cm. Seed 67, separate simulated variances under equal means. | [height_difference_mc.pdf](question_4/figures/height_difference_mc.pdf) |

The departmental count comes from the project data. The household benchmark is
from [Cats Protection](https://www.cats.org.uk/about-cp/cats-report).
The simulations draw on [Gramacy's text](https://bobby.gramacy.com/hipp0/),
especially Chapters 1, 2 and 5. Code and figures include revisions assisted by
OpenAI Codex. See the report for author contributions and full disclosures.
