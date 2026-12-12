# Question 2: prepare the NBA height dataset.
source("question_2/R/01_import_nba.R")

# Keep useful variables and convert inches to centimetres
nba_heights <- data.frame(
  player_id = nba$PLAYER_ID,
  player_name = nba$PLAYER_NAME,
  season = "2025-26",
  team = nba$TEAM_ABBREVIATION,
  age = nba$AGE,
  country = nba$COUNTRY,
  games_played = nba$GP,
  height_inches = nba$PLAYER_HEIGHT_INCHES,
  height_cm = nba$PLAYER_HEIGHT_INCHES * 2.54
)

# Save separately from the unchanged original download
dir.create(
  "data/processed",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  nba_heights,
  "data/processed/nba_player_heights.csv",
  row.names = FALSE
)

# Inspect the conversion and height summary
print(head(nba_heights[c(
  "player_name",
  "height_inches",
  "height_cm"
)]))

summary(nba_heights$height_cm)