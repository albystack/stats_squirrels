# Question 2 · Height data and model

See [the project README](../README.md#reproduce-the-report) for the R commands
to reproduce the simulations, figures and analytical check from the project root.

## NBA players

Scripts 01 and 02 use the [archived NBA player bio statistics](https://github.com/sportsdataverse/hoopR-nba-stats-raw/blob/7a5784cd41a21cbed74dd590497de55232ee23f3/nba_stats/json/leaguedashplayerbiostats/2026/regular-season_totals.json).
Each of the 582 players appeared in at least one 2025–26 regular-season game.
Each player contributes once, regardless of games played. Heights in inches
are multiplied by 2.54 to obtain centimetres in `data/processed/nba_player_heights.csv`.

## US reference for Q2 and Q3

Scripts 03 and 04 join NHANES [body measurements](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/BMX_L.htm)
and [demographics](https://wwwn.cdc.gov/Nchs/Data/Nhanes/Public/2021/DataFiles/DEMO_L.htm)
by participant ID (`SEQN`). Of 3,488 men aged 20 or older, 768 lacked a positive
examination weight and a further 30 lacked a valid measured height. The files
`us_male_heights.csv` and `us_reference_exclusions.csv` in `data/processed/`
record the retained observations and the counts at each step.

Both questions weight each measured height (`BMXHT`) by its examination
weight (`WTMEC2YR`) divided by the sum of retained weights. Q2 calculates
these proportions directly and Q3 reads the saved `sample_probability` column.
The weighted mean is 175.065 cm and the weighted standard deviation of
individual heights is 7.651 cm. Both simulations use the unrounded values
as fixed parameters in independent normal draws.

## Sensitivity analysis

Run `source("question_2/R/08_sensitivity.R")` from the repository root.
The full gap is 24.49 cm. Restricting both groups to ages 20–39 gives
23.32 cm (569 players and 672 NHANES participants). Further restricting
the NBA group to players labelled USA gives 21.91 cm (432 players).
The survey weights are renormalised within each restriction by
`weighted.mean`. This does not match exact ages or equate an NBA country
label with residence. See `question_2/results/q2_sensitivity.csv`.
