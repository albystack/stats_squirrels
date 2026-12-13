# Q2: how much does the mean height gap change with age and country restrictions?
# Run from the repository root using the prepared NBA and NHANES data.
nba <- read.csv("data/processed/nba_player_heights.csv")
us <- read.csv("data/processed/us_male_heights.csv")

compare <- function(label, players, reference) {
  stopifnot(nrow(players) > 0, nrow(reference) > 0,
            all(is.finite(players$height_cm)), all(is.finite(reference$height_cm)),
            all(is.finite(reference$exam_weight)), all(reference$exam_weight > 0))

  # Reweight the retained NHANES observations within each comparison.
  nba_mean <- mean(players$height_cm)
  us_mean <- weighted.mean(reference$height_cm, reference$exam_weight)

  data.frame(comparison = label, nba_n = nrow(players), us_n = nrow(reference),
             nba_cm = nba_mean, us_cm = us_mean, gap_cm = nba_mean - us_mean)
}

# The common age range still allows different age distributions within it.
nba_age <- subset(nba, age >= 20 & age < 40)
us_age <- subset(us, age >= 20 & age < 40)
nba_usa <- subset(nba_age, country == "USA")

sensitivity <- rbind(
  compare("Main", nba, us),
  compare("Ages 20-39", nba_age, us_age),
  compare("Ages 20-39 and USA label", nba_usa, us_age)
)

print(sensitivity, row.names = FALSE)
dir.create("question_2/results", recursive = TRUE, showWarnings = FALSE)
write.csv(sensitivity, "question_2/results/q2_sensitivity.csv", row.names = FALSE)
