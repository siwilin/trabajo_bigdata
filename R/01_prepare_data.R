# Prepare the private event dataset and local-only audit.

suppressPackageStartupMessages({
  library(jsonlite)
  library(dplyr)
  library(lubridate)
  library(readr)
})

raw_path <- Sys.getenv("SPOTIFY_RAW_PATH", "assets/data.json")
target_year <- suppressWarnings(as.numeric(Sys.getenv("SPOTIFY_YEAR", "2024")))
output_path <- "data/processed/listening_history.csv"

if (!file.exists(raw_path)) {
  stop("Spotify export not found: ", raw_path)
}

source("R/00_clean_history.R")
result <- clean_history(fromJSON(raw_path, flatten = TRUE), target_year)
history <- result$history
if (!nrow(history)) stop("No valid music events in selected year; outputs were not replaced.")

dir.create(dirname(output_path), recursive = TRUE, showWarnings = FALSE)
write_csv(history, output_path, na = "")
write_csv(result$audit, "data/processed/quality_audit.csv")
write_json(list(source_md5 = unname(tools::md5sum(raw_path)),
                processed_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
                source_rows = result$source_rows,
                exact_duplicate_rows = result$exact_duplicate_rows,
                selected_year = target_year),
           "data/processed/provenance.json", auto_unbox = TRUE, pretty = TRUE)

message("Retained events: ", nrow(history))
message("Selected year: ", target_year)
message("Observed period: ", min(history$date), " to ", max(history$date))
