# Question 2: prepare the weighted US male height reference
source("question_2/R/03_import_nhanes.R")

# 1. Select male respondents aged 20+
adult_men <- demo[
  !is.na(demo$RIAGENDR) &
    demo$RIAGENDR == 1 &
    !is.na(demo$RIDAGEYR) &
    demo$RIDAGEYR >= 20,
  c("SEQN", "RIDAGEYR", "WTMEC2YR")
]

# 2. Join their measured heights using participant ID
# Keep respondents without measurements so we can count exclusions
joined <- merge(
  adult_men,
  bmx[c("SEQN", "BMXHT", "BMIHT")],
  by = "SEQN",
  all.x = TRUE
)

stopifnot(nrow(joined) == nrow(adult_men))

# 3. Require a positive survey weight and a valid measured height
valid_weight <- is.finite(joined$WTMEC2YR) &
  joined$WTMEC2YR > 0

valid_height <- is.finite(joined$BMXHT) &
  joined$BMXHT > 0

kept <- joined[valid_weight & valid_height, ]

stopifnot(nrow(kept) > 0)

# 4. Create the shared reference dataset
# Preserve measurement comments; retain all valid recorded heights
us_heights <- data.frame(
  participant_id = kept$SEQN,
  age = kept$RIDAGEYR,
  sex = "Male",
  height_cm = kept$BMXHT,
  exam_weight = kept$WTMEC2YR,
  height_comment = kept$BMIHT
)

# Convert examination weights into sampling probabilities
us_heights$sample_probability <-
  us_heights$exam_weight / sum(us_heights$exam_weight)

stopifnot(
  anyDuplicated(us_heights$participant_id) == 0,
  abs(sum(us_heights$sample_probability) - 1) < 1e-10
)

# 5. Record the exclusions
exclusions <- data.frame(
  stage = c(
    "Adult male respondents",
    "Excluded: no positive examination weight",
    "Excluded: valid weight but missing or invalid height",
    "Retained in reference"
  ),
  count = c(
    nrow(adult_men),
    sum(!valid_weight),
    sum(valid_weight & !valid_height),
    nrow(us_heights)
  )
)

# 6. Save the prepared data and exclusion record
dir.create("data/processed", recursive = TRUE, showWarnings = FALSE)

write.csv(
  us_heights,
  "data/processed/us_male_heights.csv",
  row.names = FALSE
)

write.csv(
  exclusions,
  "data/processed/us_reference_exclusions.csv",
  row.names = FALSE
)

# 7. Calculate summaries of the weighted reference distribution
reference_mean <- sum(
  us_heights$sample_probability * us_heights$height_cm
)

reference_sd <- sqrt(sum(
  us_heights$sample_probability *
    (us_heights$height_cm - reference_mean)^2
))

print(exclusions)

cat("Weighted mean height:", round(reference_mean, 2), "cm\n")
cat("Weighted SD of individual heights:", round(reference_sd, 2), "cm\n")