# Pure transformation: no file writes, suitable for synthetic regression tests.
clean_history <- function(raw, target_year = 2024L) {
  if (length(target_year) != 1L || is.na(target_year) ||
      !is.finite(target_year) || target_year != as.integer(target_year)) {
    stop("SPOTIFY_YEAR must be a single integer year.")
  }
  required <- c("ts", "ms_played", "master_metadata_track_name",
                "master_metadata_album_artist_name")
  missing <- setdiff(required, names(raw))
  if (length(missing)) stop("Missing required columns: ", paste(missing, collapse = ", "))
  raw <- tibble::as_tibble(raw)
  for (field in c("master_metadata_album_album_name", "spotify_track_uri", "skipped", "offline")) {
    if (!field %in% names(raw)) raw[[field]] <- rep(NA, nrow(raw))
  }
  text_field <- function(x) dplyr::na_if(trimws(as.character(x)), "")
  flag <- function(x) {
    x <- tolower(as.character(x))
    dplyr::case_when(x %in% c("true", "1") ~ TRUE,
                    x %in% c("false", "0") ~ FALSE, TRUE ~ NA)
  }
  events <- raw |>
    dplyr::transmute(
      played_at_utc = lubridate::ymd_hms(ts, quiet = TRUE, tz = "UTC"),
      local_end = lubridate::with_tz(played_at_utc, "Europe/Madrid"),
      # Offset included to disambiguate repeated clocks during autumn DST.
      played_at = format(local_end, "%Y-%m-%dT%H:%M:%S%z"),
      date = lubridate::as_date(local_end),
      year = lubridate::year(local_end),
      month = lubridate::as_date(lubridate::floor_date(local_end, "month")),
      week = lubridate::as_date(lubridate::floor_date(local_end, "week", week_start = 1)),
      hour = lubridate::hour(local_end),
      weekday = c("Monday", "Tuesday", "Wednesday", "Thursday", "Friday", "Saturday", "Sunday")[
        lubridate::wday(local_end, week_start = 1)],
      track = text_field(master_metadata_track_name),
      artist = text_field(master_metadata_album_artist_name),
      album = text_field(master_metadata_album_album_name),
      track_uri = text_field(spotify_track_uri),
      ms_played = suppressWarnings(as.numeric(ms_played)),
      minutes_played = ms_played / 60000,
      skipped = flag(skipped),
      offline = flag(offline),
      # Length-prefixed fallback avoids delimiter collisions.
      track_key = dplyr::coalesce(track_uri, paste0("local:", nchar(artist), ":", artist, track)),
      exclusion = dplyr::case_when(
        is.na(played_at_utc) ~ "Invalid timestamp",
        year != target_year ~ "Outside selected local year",
        is.na(track) | is.na(artist) ~ "Missing track or artist",
        !is.finite(ms_played) | ms_played <= 0 ~ "Invalid or non-positive duration",
        TRUE ~ "Retained"
      )
    )
  audit <- events |> dplyr::count(exclusion, name = "rows")
  history <- events |>
    dplyr::filter(exclusion == "Retained") |>
    dplyr::select(-exclusion, -local_end) |>
    dplyr::arrange(played_at_utc)
  list(history = history, audit = audit, source_rows = nrow(raw),
       exact_duplicate_rows = sum(duplicated(raw)))
}
