# Spotify Listening Analytics

Portfolio project that transforms a Spotify listening export into a reproducible
analytics pipeline, an English R/Quarto report and a Power BI Desktop prototype.

[Read the portfolio](https://siwilin.github.io/trabajo_bigdata/portfolio.html)
or open the prebuilt [HTML](docs/portfolio.html) locally. GitHub Pages availability
depends on the repository's deployment settings.

## Project structure

- `R/01_prepare_data.R`: cleans the Spotify export and removes personal fields.
- `R/00_clean_history.R`: pure transformation with explicit missing-data policy.
- `R/02_build_metrics.R`: creates analysis and dashboard tables.
- `R/03_verify_metrics.R`: reconciles units, calendar fields, keys and aggregates.
- `R/99_run_pipeline.R`: runs the complete pipeline.
- `data/processed/`: generated CSV files for analysis and Power BI.
- `powerbi/`: dashboard layout and data-model documentation.
- `portfolio.qmd`: international English narrative report with methodology,
  data definitions, limitations and analytical conclusions.

## Run the pipeline

Restore the project environment with `renv`:

```r
install.packages("renv")
renv::restore()
```

Then run from the project root:

```r
source("R/99_run_pipeline.R")
```

The dependency versions are recorded in [renv.lock](renv.lock), so a new
machine can recreate the same R environment with `renv::restore()`.

R and Quarto must be installed. Raw data is not distributed with this repository.
Place your own extended-history JSON at `assets/data.json`, or supply another path.
A different local export can be used
without changing the code:

```r
Sys.setenv(SPOTIFY_RAW_PATH = "data/raw/my_spotify_export.json")
source("R/99_run_pipeline.R")
```

The pipeline analyses 2024 by default. To analyse another year, set
`SPOTIFY_YEAR` before running it:

```r
Sys.setenv(SPOTIFY_YEAR = "2023")
source("R/99_run_pipeline.R")
```

## Power BI

Import the generated files from `data/processed/` and follow the model and page
specification in [powerbi/README.md](powerbi/README.md). The original JSON
should stay local because Spotify exports can include sensitive fields.

## Portfolio deliverables

1. Render `portfolio.qmd` to create the English HTML report.
2. Import the generated tables into Power BI and apply the model and DAX measures.
3. Add dashboard screenshots and a short case study when the Power BI file is ready.

## Verification

From the project root:

```powershell
Rscript tests/test_pipeline.R
Rscript R/99_run_pipeline.R
Rscript R/03_verify_metrics.R
quarto render
python scripts/check_agents.py
Rscript scripts/check_publication.R
```

The synthetic regression suite needs no personal export. The pipeline and render
do require your local JSON. The pipeline creates a local exclusion audit and
source fingerprint; output CSVs are not committed. Quarto renders only the
English home page and portfolio, replacing the older public site.

## Definitions and limitations

An event is a retained row with a valid end timestamp, non-empty artist/track and
positive finite duration in the chosen Madrid-local year. It is not necessarily
a completed song or an official Spotify stream. Unknown flags remain unknown.
Track identity is URI-first, with an artist/title fallback for local tracks.
Artist identity uses names, not stable artist IDs. The last observed month is
partial; this single-account analysis does not establish seasonality or causality.

Power BI import and locale handling are in [the guide](powerbi/README.md).
Overview was shown in Desktop; the current PBIX and further pages are not
validated by repository tests.

## Agent workflow and review

Adapted from data-project-agent-template 1.0.0: seven role contracts, at most
two active children, preflight and independent delivery review. See
[AGENTS.md](AGENTS.md), [PROJECT.md](PROJECT.md), [NEXT.md](NEXT.md) and
[review evidence](review/REVIEW.md). The catalogue validator checks files only;
native role loading is not proven in this host. R packages remain in renv;
the Python checker needs no third-party packages.

Raw exports, processed histories, local IDE settings and PBIX files stay local.
The previously tracked raw JSON is removed from the current Git tree, but past
commits may still contain it. This change does not rewrite Git history.
Legacy source files index.R and my_trabajo_bigdata.qmd are historical reference,
excluded from the current build.
