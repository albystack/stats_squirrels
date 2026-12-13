# Statistical Squirrels

**Exploring Statistics Through Simulation** is our group project for Computational Mathematics II (MATH2731) at Durham University.

We used R to investigate how unusual an observation is under a given statistical model. For each question, we simulated samples under a null hypothesis and compared the results with observed data or a theoretical prediction.

## How to run the project

Open `project-github.Rproj` in RStudio and run the commands below in the R console from the repository root. Each question can be run independently using the data included in the repository.

### Question 1 — Cat ownership (Han)

We simulated 1,000,000 groups of 22 people to investigate whether the observed 10 cat owners among the department's statisticians were unusual under a UK household cat-ownership benchmark of 27%.

Run the following command from the repository root:

```r
source("question_1/Q1.R", chdir = TRUE)
```

The script performs a two-sided Monte Carlo test using probability-mass ordering and compares the simulated p-value with the exact binomial test. A fixed random seed (`set.seed(1)`) ensures reproducibility.

The script generates and saves [Figure 1](question_1/Q1_Cat_ownership.pdf), highlighting both tails of the simulated null distribution.

#### Sensitivity analysis

To reproduce the sensitivity analysis reported in Section 2, change the benchmark parameter near the bottom of `Q1.R`:

```r
theta <- 0.27  # UK household ownership benchmark
```

Set `theta` to `0.26` or `0.28` and rerun the script. The expected exact two-sided binomial p-values are:

| Benchmark | Exact p-value |
|-----------|---------------|
| 26%       | 0.04972       |
| 27%       | 0.05749       |
| 28%       | 0.09310       |

After completing the sensitivity analysis, restore `theta <- 0.27` and rerun the script to regenerate the original Figure 1.

### Question 2 — NBA player heights (Alberto)

We compared the mean height of 582 NBA players from the 2025–26 regular season with 10,000 simulated sample means from a normal model fitted to weighted NHANES height data for US men aged 20 and over.

```r
source("question_2/R/05_simulate_q2.R")
source("question_2/R/06_plot_q2.R")
source("question_2/R/07_analytical_check.R")
source("question_2/R/08_sensitivity.R")
```

Run the scripts in order to save the [simulation results](question_2/results/) and [Figure 2](question_2/figures/q2_height_comparison.pdf), then check the result with a one-sided z-test. If installed, `BSDA` provides an additional check.

The final script saves the [sensitivity results](question_2/results/q2_sensitivity.csv). It repeats the comparison for ages 20–39 in both groups, then further restricts the NBA players to those labelled USA.

### Question 3 — Sampling distributions (Mehdi)

Using the same US height model, we simulated 10,000 samples for each sample size (5, 20 and 80). We examined how sample size affects the spread of the sample mean and the probability of exceeding the reference mean by at least 2 cm.

```r
source("question_3/R/Q3_Sampling_Distribution.R")
```


The script prints the simulated and theoretical results, saves the [numerical results](question_3/results/q3_results.csv), including exceedance counts and Monte Carlo standard errors, and generates the [sampling distributions figure](question_3/figures/q3_sampling_distributions.pdf). A fixed random seed (`set.seed(42)`) ensures reproducibility. No additional R packages are required.


### Question 4 — Comparing NBA players by country (Keller)

Using the [NBA data](data/processed/nba_player_heights.csv) from Question 2, we compared 440 players labelled USA with 142 players with other country labels. We simulated 100,000 differences in sample means under the assumption of equal population means, allowing the group variances to differ.

```r
source("question_4/Q4.r")
```

You can run this script independently of Question 2. It prints the observed difference (USA minus international, −2.412 inches), the estimated two-sided p-value and its 95% upper confidence bound. It saves [Figure 4](question_4/figures/fig4_nba_height_difference.pdf) and displays it in RStudio.

## Optional — Rebuild the height data

Questions 2, 3 and 4 use the prepared files in [data/processed](data/processed/). To recreate them from [data/raw](data/raw/), install `jsonlite` and `foreign` if needed, then run the following before the analyses.

```r
source("question_2/R/02_prepare_nba.R")
source("question_2/R/04_prepare_us_reference.R")
```

These scripts automatically run the corresponding import scripts (01 and 03).
