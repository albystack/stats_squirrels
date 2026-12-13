# Statistical Squirrels

**Exploring Statistics Through Simulation** is our group project for Computational Mathematics II (MATH2731) at Durham University.

We used R to investigate how unusual an observation is under a given statistical model. For each question, we simulated samples under a null hypothesis and compared the results with observed data or a theoretical prediction.

## How to run the project

Open `project-github.Rproj` in RStudio and run the commands below in the R console from the repository root. Each question can be run independently using the data included in the repository.

### Question 1 — Cat ownership (Han)

We simulated one million groups of 22 people to test whether the 10 cat owners among the department's statisticians were unusual under a UK household ownership rate of 27%.

```r
source("question_1/Q1.R", chdir = TRUE)
```

The script prints the simulated and exact binomial p-values. Saving the plot requires Cairo graphics support. The [cat ownership figure](question_1/Q1_Cat_ownership.pdf) is also included.

### Question 2 — NBA player heights (Alberto)

We compared the mean height of 582 NBA players from the 2025–26 regular season with 10,000 simulated sample means from a normal model fitted to weighted NHANES height data for US men aged 20 and over.

```r
source("question_2/R/05_simulate_q2.R")
source("question_2/R/06_plot_q2.R")
source("question_2/R/07_analytical_check.R")
```

These scripts save the [simulation results](question_2/results/) and [height comparison figure](question_2/figures/q2_height_comparison.pdf), then check the result using a one-sided z-test. If installed, `BSDA` provides an additional check.

### Question 3 — Sampling distributions (Mehdi)

Using the same US height model, we simulated 10,000 samples for each sample size (5, 20 and 80). We examined how sample size affects the spread of the sample mean and the probability of exceeding the reference mean by at least 2 cm.

```r
source("question_3/R/Q3_Sampling_Distribution.R")
```

The script prints the simulated and theoretical results and saves the [sampling distributions figure](question_3/figures/q3_sampling_distributions.pdf).

### Question 4 — Comparing NBA players by country (Keller)

We tested whether mean height differed between the 440 players labelled USA and the 142 players with other country labels. We simulated 100,000 differences in sample means under the assumption of equal population means.

```r
source("question_4/Q4.r")
```

The script prints the observed difference in inches, the Monte Carlo p-value estimate and its 95% upper confidence bound. It saves [Figure 4](question_4/figures/fig4_nba_height_difference.pdf) and also displays it in RStudio.

## Optional — Rebuild the height data

Questions 2, 3 and 4 use the prepared files in [data/processed](data/processed/). To recreate them from [data/raw](data/raw/), install `jsonlite` and `foreign` if needed, then run the following before the analyses.

```r
source("question_2/R/02_prepare_nba.R")
source("question_2/R/04_prepare_us_reference.R")
```

These scripts automatically run the corresponding import scripts (01 and 03).
