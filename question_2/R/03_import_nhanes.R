# Question 2: import the NHANES 2021-2023 source files.

if (!dir.exists("question_2")) {
  stop("Open your stats_squirrels RStudio project first.")
}

# 1. Download the original files
dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

base_url <- paste0(
  "https://wwwn.cdc.gov/Nchs/Data/Nhanes/",
  "Public/2021/DataFiles/"
)

files <- c("BMX_L.xpt", "DEMO_L.xpt")

for (filename in files) {
  destination <- file.path(
    "data/raw",
    paste0("nhanes_", filename)
  )
  
  if (!file.exists(destination)) {
    download.file(
      paste0(base_url, filename),
      destfile = destination,
      mode = "wb"
    )
  }
}

# 2. Import the SAS transport files into R
bmx <- foreign::read.xport("data/raw/nhanes_BMX_L.xpt")
demo <- foreign::read.xport("data/raw/nhanes_DEMO_L.xpt")

# 3. Check the required columns and participant IDs
stopifnot(
  all(c("SEQN", "BMXHT") %in% names(bmx)),
  all(c("SEQN", "RIAGENDR", "RIDAGEYR", "WTMEC2YR") %in%
        names(demo)),
  !anyNA(bmx$SEQN),
  !anyNA(demo$SEQN),
  anyDuplicated(bmx$SEQN) == 0,
  anyDuplicated(demo$SEQN) == 0
)

cat("Body-measurement records:", nrow(bmx), "\n")
cat("Demographic records:", nrow(demo), "\n")

# 4. Inspect the columns we will use
print(head(bmx[c("SEQN", "BMXHT")]))

print(head(demo[c(
  "SEQN",
  "RIAGENDR",
  "RIDAGEYR",
  "WTMEC2YR"
)]))