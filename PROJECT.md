# Project brief

- Name: Spotify Listening Analytics; kind: personal descriptive analytics.
- Audience: international portfolio reviewers; demonstrate R, Quarto, data
  quality, metric design and a Power BI handoff.
- Question: how do frequency, listening duration, catalogue breadth and timing
  vary within this account's observed history?
- Source: user-owned Spotify extended-history JSON, local only. No raw-data
  redistribution licence assumed. Source fingerprint is generated locally by
  the pipeline; request/download date is not known.
- Window: configurable SPOTIFY_YEAR (default 2024), partial observed year.
- Grain: one retained source event, not a completed song or official stream.
  No event identifier is supplied; exact duplicates are counted and audited,
  not silently dropped. Artist key is display name; tracks use URI with a
  title/artist fallback when URI is missing. Aggregates reconcile to event totals.
- Time: ts is an end timestamp in UTC; calendar fields use Europe/Madrid.
  Durations are attributed to the event end date/hour, not split across bins.
- Metrics: plays=count of valid rows; minutes=sum(ms_played)/60000;
  hours=minutes/60. Unknown flags remain missing, never become FALSE.
- Privacy: raw/processed CSVs and local Power BI files stay untracked. Public
  HTML contains selected aggregates and musical preferences, not raw records.
- Out of scope: causal/clinical claims, predictions, official Wrapped replication,
  Spotify API enrichment, Power BI publishing and rewriting past Git history.
- Environment: R with renv.lock, Quarto; no database or Python venv required.
- Restore: Rscript -e "renv::restore()".
- Transform: Rscript R/99_run_pipeline.R.
- Verify: Rscript tests/test_pipeline.R; Rscript R/03_verify_metrics.R.
- Present: quarto render (only index.qmd and portfolio.qmd).
- Infrastructure: python scripts/check_agents.py (static registry contract).
- Acceptance: timezone boundaries/DST, invalid inputs, missing flags and URI
  grouping tested; aggregates reconcile; generated HTML reviewed; staged
  publication contains no raw export, row-level CSV or local environment.
- Authorization: user requested project review, application of the sibling
  agent template, commit and upload to origin GitHub. No force-push authorized.
