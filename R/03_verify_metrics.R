# Read-only reconciliation of actual generated outputs.
verify_metrics <- function(path = "data/processed") {
  read <- function(name) readr::read_csv(file.path(path, paste0(name, ".csv")),
    show_col_types = FALSE,
    col_types = if (name == "listening_history") readr::cols(played_at = readr::col_character()) else NULL)
  x <- read("listening_history")
  s <- read("summary")
  audit <- read("quality_audit")
  provenance <- jsonlite::fromJSON(file.path(path, "provenance.json"))
  assert <- function(ok, message) if (!isTRUE(ok)) stop(message)
  equal <- function(a, b) isTRUE(all.equal(as.numeric(a), as.numeric(b), tolerance = 1e-10))
  assert(nrow(x) > 0 && nrow(s) == 1, "Empty or invalid summary.")
  assert(equal(nrow(x), s$plays), "Event total mismatch.")
  assert(equal(sum(x$ms_played) / 60000, s$minutes_played), "Minute total mismatch.")
  assert(equal(s$hours_played, s$minutes_played / 60), "Hour conversion mismatch.")
  assert(equal(x$minutes_played, x$ms_played / 60000), "Row duration mismatch.")
  assert(all(is.finite(x$ms_played) & x$ms_played > 0), "Invalid retained duration.")
  assert(!anyNA(x$track_key), "Missing track key.")
  assert(equal(dplyr::n_distinct(x$track_key), s$unique_tracks), "Track count mismatch.")
  assert(equal(dplyr::n_distinct(x$artist), s$unique_artists), "Artist count mismatch.")
  end <- lubridate::with_tz(lubridate::ymd_hms(x$played_at_utc, tz = "UTC"), "Europe/Madrid")
  assert(all(x$played_at == format(end, "%Y-%m-%dT%H:%M:%S%z")), "Local timestamp offset lost during CSV round trip.")
  assert(all(as.Date(x$date) == lubridate::as_date(end)), "Local date mismatch.")
  assert(all(x$hour == lubridate::hour(end)), "Local hour mismatch.")
  assert(all(as.Date(x$month) == lubridate::as_date(lubridate::floor_date(end, "month"))), "Month mismatch.")
  assert(all(as.Date(x$week) == lubridate::as_date(lubridate::floor_date(end, "week", week_start = 1))), "Week mismatch.")
  assert(all(lubridate::year(end) == provenance$selected_year), "Year mismatch.")
  assert(equal(sum(audit$rows), provenance$source_rows), "Audit does not reconcile to source.")
  assert(equal(sum(audit$rows[audit$exclusion == "Retained"]), nrow(x)), "Audit retained mismatch.")
  keys <- list(artist_daily = c("date", "artist"), track_daily = c("date", "track_key"),
               artist_summary = "artist", track_summary = "track_key",
               weekly_summary = "week", daily_summary = "date", hourly_summary = "hour")
  for (name in names(keys)) {
    a <- read(name)
    assert(!anyDuplicated(a[keys[[name]]]), paste(name, "duplicate aggregate keys"))
    assert(equal(sum(a$plays), s$plays), paste(name, "event mismatch"))
    assert(equal(sum(a$minutes_played), s$minutes_played), paste(name, "duration mismatch"))
  }
  assert(!any(c("ip_addr", "username", "platform", "conn_country") %in% names(x)), "Unexpected private field.")
  message("PASS: event/artist/track/date aggregates, units, local calendar and audit reconcile.")
}
verify_metrics()
