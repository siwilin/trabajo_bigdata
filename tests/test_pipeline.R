# Synthetic regression checks; no private data needed.
source("R/00_clean_history.R")
raw <- tibble::tibble(
  ts = c("2023-12-31T23:30:00Z", "2024-03-31T01:30:00Z",
         "2024-10-27T00:30:00Z", "2024-10-27T01:30:00Z",
         "2024-12-31T23:30:00Z", "bad", "2024-01-02T00:00:00Z",
         "2024-01-02T00:00:01Z", "2024-01-02T00:00:02Z"),
  ms_played = c(30000, 60000, 29999, 30000, 1, 1, 0, Inf, 1),
  master_metadata_track_name = c(rep("Test track", 8), "  "),
  master_metadata_album_artist_name = rep("Test artist", 9),
  skipped = c(NA, TRUE, FALSE, NA, rep(FALSE, 5))
)
r <- clean_history(raw, 2024)
x <- r$history
stopifnot(nrow(x) == 4, sum(r$audit$rows) == nrow(raw),
          as.character(x$date[1]) == "2024-01-01",
          as.character(x$month[1]) == "2024-01-01",
          as.character(x$week[1]) == "2024-01-01",
          identical(x$hour, c(0L, 3L, 2L, 2L)),
          grepl("\\+0200$", x$played_at[3]), grepl("\\+0100$", x$played_at[4]),
          all(is.na(x$offline)), is.na(x$skipped[1]),
          length(unique(x$track_key)) == 1,
          sum(x$ms_played >= 30000) == 3,
          isTRUE(all.equal(x$minutes_played, x$ms_played / 60000)))
stopifnot(inherits(try(clean_history(raw, NA), silent = TRUE), "try-error"),
          inherits(try(clean_history(raw, 2024.5), silent = TRUE), "try-error"),
          inherits(try(clean_history(raw[, "ts", drop = FALSE]), silent = TRUE), "try-error"),
          nrow(clean_history(raw, 1990)$history) == 0)
# Same URI remains one identity despite display-metadata changes.
raw2 <- raw[1:2, ]
raw2$spotify_track_uri <- c("spotify:track:synthetic", "spotify:track:synthetic")
raw2$master_metadata_track_name <- c("Original", "Updated title")
stopifnot(length(unique(clean_history(raw2)$history$track_key)) == 1)
stopifnot(clean_history(rbind(raw2, raw2[1, ]))$exact_duplicate_rows == 1)
# Separate unknown-URI songs must not collapse into one missing category.
raw2$spotify_track_uri <- c(NA, NA)
stopifnot(length(unique(clean_history(raw2)$history$track_key)) == 2)
raw2$ms_played <- c("not-a-number", "-1")
stopifnot(nrow(clean_history(raw2)$history) == 0)
message("PASS: synthetic UTC/year/DST boundaries, durations, flags, schema, identity and duplicates.")
