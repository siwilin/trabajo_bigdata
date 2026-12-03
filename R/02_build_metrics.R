# Build local aggregate tables for analysis and Power BI.

suppressPackageStartupMessages({
  library(dplyr)
  library(purrr)
  library(readr)
  library(lubridate)
})

input_path <- "data/processed/listening_history.csv"
output_dir <- "data/processed"

if (!file.exists(input_path)) {
  stop("Run R/01_prepare_data.R first.")
}

listening <- read_csv(input_path, show_col_types = FALSE,
                      col_types = cols(played_at = col_character(),
                                       track_uri = col_character(), album = col_character())) |>
  mutate(
    date = as_date(date),
    month = as_date(month),
    week = as_date(week)
  )

artist_daily <- listening |>
  group_by(date, artist) |>
  summarise(
    plays = n(),
    minutes_played = sum(minutes_played),
    .groups = "drop"
  )

track_daily <- listening |>
  group_by(date, track_key) |>
  summarise(
    track_uri = first(track_uri), track = first(track), artist = first(artist),
    plays = n(),
    minutes_played = sum(minutes_played),
    .groups = "drop"
  )

artist_summary <- listening |>
  group_by(artist) |>
  summarise(
    plays = n(),
    minutes_played = sum(minutes_played),
    active_days = n_distinct(date),
    .groups = "drop"
  ) |>
  arrange(desc(plays), desc(minutes_played), artist)

track_summary <- listening |>
  group_by(track_key) |>
  summarise(
    track_uri = first(track_uri), track = first(track), artist = first(artist),
    plays = n(),
    minutes_played = sum(minutes_played),
    active_days = n_distinct(date),
    .groups = "drop"
  ) |>
  arrange(desc(plays), desc(minutes_played), track, artist)

weekly_summary <- listening |>
  group_by(week) |>
  summarise(
    plays = n(),
    minutes_played = sum(minutes_played),
    unique_artists = n_distinct(artist),
    unique_tracks = n_distinct(track_key),
    .groups = "drop"
  ) |>
  arrange(week)

daily_summary <- listening |>
  group_by(date) |>
  summarise(
    plays = n(),
    minutes_played = sum(minutes_played),
    unique_artists = n_distinct(artist),
    unique_tracks = n_distinct(track_key),
    .groups = "drop"
  ) |>
  arrange(date)

hourly_summary <- listening |>
  group_by(hour) |>
  summarise(
    plays = n(),
    minutes_played = sum(minutes_played),
    .groups = "drop"
  ) |>
  arrange(hour)

summary <- listening |>
  summarise(
    period_start = min(date),
    period_end = max(date),
    plays = n(),
    minutes_played = sum(minutes_played),
    hours_played = minutes_played / 60,
    unique_artists = n_distinct(artist),
    unique_tracks = n_distinct(track_key),
    unique_albums = n_distinct(album, na.rm = TRUE)
  )

tables <- list(
  listening_history = listening,
  artist_daily = artist_daily,
  track_daily = track_daily,
  artist_summary = artist_summary,
  track_summary = track_summary,
  weekly_summary = weekly_summary,
  daily_summary = daily_summary,
  hourly_summary = hourly_summary,
  summary = summary
)

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)
walk2(tables, names(tables), ~ write_csv(.x, file.path(output_dir, paste0(.y, ".csv")), na = ""))
