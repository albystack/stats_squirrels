# Descriptive restriction only. This is not an age-matched sample.
nba <- read.csv("data/processed/nba_player_heights.csv")
us <- read.csv("data/processed/us_male_heights.csv")
compare <- function(label, players, reference) {
  m <- mean(players$height_cm)
  u <- weighted.mean(reference$height_cm, reference$exam_weight)
  data.frame(comparison = label, nba_n = nrow(players), us_n = nrow(reference),
             nba_cm = m, us_cm = u, gap_cm = m - u)
}
sensitivity <- rbind(
  compare("Main", nba, us),
  compare("Ages 20-39", subset(nba, age >= 20 & age < 40),
          subset(us, age >= 20 & age < 40)),
  compare("Ages 20-39 and USA label", subset(nba, country == "USA" & age >= 20 & age < 40),
          subset(us, age >= 20 & age < 40))
)
print(sensitivity)
dir.create("question_2/results", recursive = TRUE, showWarnings = FALSE)
write.csv(sensitivity, "question_2/results/q2_sensitivity.csv", row.names = FALSE)
