# Question2: file to import and inspect the NBA data, from NBA stats, archived by SportsDataverse. You should run this from the main project folder. 

# 1. Check the folder exists
if (!dir.exists("question_2")) {
  stop("Open your stats_squirrels RStudio project first.")
}

# 2. Download the original JSON file
nba_url <- paste0(
  "https://raw.githubusercontent.com/",
  "sportsdataverse/hoopR-nba-stats-raw/",
  "7a5784cd41a21cbed74dd590497de55232ee23f3/",
  "nba_stats/json/leaguedashplayerbiostats/",
  "2026/regular-season_totals.json"
)

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
raw_file <- "data/raw/nba_2025_26_bio.json"

# Keep an existing download unchanged
if (!file.exists(raw_file)) {
  download.file(nba_url, destfile = raw_file, mode = "wb")
}

# 3. Read the JSON and confirm the season
nba_json <- jsonlite::read_json(
  raw_file,
  simplifyVector = FALSE
)

stopifnot(
  nba_json$parameters$Season == "2025-26",
  nba_json$parameters$SeasonType == "Regular Season"
)

# 4. Find the player statistics table
tables <- Filter(
  function(x) identical(x$name, "LeagueDashPlayerBioStats"),
  nba_json$resultSets
)

stopifnot(length(tables) == 1)

nba_table <- tables[[1]]
headers <- unlist(nba_table$headers, use.names = FALSE)

# Convert each player record into a row, JSON null values become R missing values (NA)
rows <- lapply(nba_table$rowSet, function(row) {
  stopifnot(length(row) == length(headers))
  
  row <- lapply(row, function(value) {
    if (is.null(value)) NA else value
  })
  
  as.data.frame(
    setNames(row, headers),
    stringsAsFactors = FALSE
  )
})

nba <- do.call(rbind, rows)
rownames(nba) <- NULL

# 5. Check the imported data
stopifnot(
  nrow(nba) == 582,
  !anyNA(nba$PLAYER_ID),
  anyDuplicated(nba$PLAYER_ID) == 0,
  !anyNA(nba$TEAM_ID),
  length(unique(nba$TEAM_ID)) == 30,
  all(nba$GP >= 1),
  all(is.finite(nba$PLAYER_HEIGHT_INCHES)),
  all(nba$PLAYER_HEIGHT_INCHES > 0)
)

cat("Players:", nrow(nba), "\n")
cat("Teams:", length(unique(nba$TEAM_ID)), "\n")
cat("Duplicate player IDs:", sum(duplicated(nba$PLAYER_ID)), "\n")
cat("Missing heights:", sum(is.na(nba$PLAYER_HEIGHT_INCHES)), "\n")

# 6. Display a few useful columns
print(head(nba[c(
  "PLAYER_ID",
  "PLAYER_NAME",
  "TEAM_ABBREVIATION",
  "PLAYER_HEIGHT",
  "PLAYER_HEIGHT_INCHES",
  "GP"
)]))