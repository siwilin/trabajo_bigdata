# Read-only publication checks against the current Git index and HTML outputs.
paths <- system2("git", "ls-files", stdout = TRUE)
stopifnot(is.null(attr(paths, "status")))
forbidden <- paste0("^assets/data[.]json$|^data/(raw/|processed/.*[.](csv|json)$)|",
                    "[.](pbix|pbit)$|^[.]env($|[.])|^[.]Renviron$|",
                    "^[.]vscode/|^renv/(library|sandbox|staging)/")
if (any(grepl(forbidden, paths))) stop("Private/local artifacts in Git index.")
for (file in c("docs/index.html", "docs/portfolio.html", "docs/search.json")) {
  stopifnot(file.exists(file))
  content <- paste(readLines(file, warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  for (pattern in c("C:/Users/", "C:\\Users\\", '"ip_addr":', '"username":', "PRIVATE KEY-----")) {
    if (grepl(pattern, content, fixed = TRUE)) stop("Possible private content: ", file)
  }
}
report <- paste(readLines("docs/portfolio.html", warn = FALSE, encoding = "UTF-8"), collapse = "\n")
cards <- gregexpr('<div class="kpi-card">', report, fixed = TRUE)[[1]]
stopifnot(length(cards) == 4, cards[1] > 0,
          grepl("Source-to-analysis audit", report, fixed = TRUE),
          grepl("How the counting rule changes the result", report, fixed = TRUE))
index <- jsonlite::fromJSON("docs/search.json")
stopifnot(all(grepl("^(index|portfolio)[.]html($|#)", index$href)))
message("PASS: index excludes private/local artifacts; HTML cards, methodology and search targets validated.")
