# Statistical Squirrels 

Computational Mathematics II Group Project: **Exploring Statistics Through Simulation**

- **Han:** Introduction, Q1
- **Alberto:** Q2, shared NBA height data 
- **Mehdi:** Q3
- **Keller** Q4

## Files 

- `data/raw/` - original dataset 
- `data/processed/` - cleaned dataset 
- `question_2/` - Alherto R code and figures
- `question_3/` - Mehdi's R code and figures


Report and working notes are maintained on Overleaf. More to come...

## How to run Question 3

Question 3 investigates sampling distributions and the effect of sample size under a normal null model.

Requirements:
- R (no additional packages required).
- `data/processed/us_male_heights.csv`

From the root directory of the repository, run the following command in the R console:

```r
source("question_3/R/Q3_Sampling_Distribution.R")
```

The script uses a fixed random seed (42) and generates 10,000 samples for each sample size (5, 20 and 80).

It calculates simulated and theoretical standard errors and right-tail probabilities, and saves the final figure to:

`question_3/figures/q3_sampling_distributions.pdf`
