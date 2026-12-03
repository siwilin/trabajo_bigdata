# Power BI dashboard

Status: Overview was demonstrated in Desktop during development. The PBIX is
local, not part of this repository. Further pages, DAX changes and refresh must
be validated in Desktop; no published service report is claimed.

## Import without locale errors

Import `data/processed/listening_history.csv` via Get data > Text/CSV.
The CSV excludes network identifiers but still contains personal listening
history. Keep all CSVs and PBIX files local; publish reviewed aggregates only.

In Power Query remove the automatic **Changed Type** step before changing
decimal parsing. Applying a locale after a corrupted numeric conversion cannot
recover the original decimal point. Use **Decimal number / English (United
States)** for minutes, regardless of the interface language.

A ready-to-paste query is [Listening.pq](Listening.pq): edit its source path
and paste into Advanced Editor. Name the query `Listening`. It sets:

| Columns | Type |
|---|---|
| played_at_utc, played_at | Date/Time/Timezone |
| date, month, week | Date |
| year, hour, ms_played | Whole number |
| minutes_played | Decimal number, en-US |
| skipped, offline | True/False; blank remains unknown |
| track, artist, album, track_uri, track_key, weekday | Text |

Use the precomputed date/hour columns for Madrid bins: Power Query's system
timezone must not silently redefine them. Timestamps represent event endings.

## Date dimension

Create with **Modeling > New table**:

```DAX
Dates =
ADDCOLUMNS(
    CALENDAR(DATE(YEAR(MIN(Listening[date])), 1, 1),
             DATE(YEAR(MAX(Listening[date])), 12, 31)),
    "Year", YEAR([Date]),
    "Month", FORMAT([Date], "mmm yyyy", "en-US"),
    "Month Sort", YEAR([Date]) * 100 + MONTH([Date]),
    "Weekday Number", WEEKDAY([Date], 2),
    "Weekday", FORMAT([Date], "dddd", "en-US"),
    "Week Start", [Date] - WEEKDAY([Date], 2) + 1
)
```

Sort Month by Month Sort, Weekday by Weekday Number. Mark Dates as a date table
using Date. Create an active single-direction relationship using **Manage
relationships > New**, selecting Date/date (not Weekday/weekday):

```text
Dates[Date] 1 ---- * Listening[date]
```

This diagram is not DAX. The calendar spans complete years, but source coverage
may be incomplete. In the visual also select Sort axis > Month > Ascending.

## Measures

Create **one measure at a time** using New measure. Durations use integer
milliseconds to avoid locale-related decimal errors:

```DAX
Total Events = COUNTROWS(Listening)

Listening Minutes = DIVIDE(SUM(Listening[ms_played]), 60000)

Listening Hours = DIVIDE([Listening Minutes], 60)

Unique Artists = DISTINCTCOUNTNOBLANK(Listening[artist])

Unique Tracks = DISTINCTCOUNTNOBLANK(Listening[track_key])

Unique Albums = DISTINCTCOUNTNOBLANK(Listening[album])

Average Event Minutes = DIVIDE(AVERAGE(Listening[ms_played]), 60000)

Median Event Minutes = DIVIDE(MEDIAN(Listening[ms_played]), 60000)

Active Days = DISTINCTCOUNT(Listening[date])

Skipped Events = CALCULATE([Total Events], Listening[skipped] = TRUE())

Offline Events = CALCULATE([Total Events], Listening[offline] = TRUE())

Short Events = CALCULATE([Total Events], Listening[ms_played] < 30000)

Known Skip Events =
COUNTROWS(FILTER(Listening, NOT ISBLANK(Listening[skipped])))

Skip Share (known) = DIVIDE([Skipped Events], [Known Skip Events])

Known Offline Events =
COUNTROWS(FILTER(Listening, NOT ISBLANK(Listening[offline])))

Offline Share (known) = DIVIDE([Offline Events], [Known Offline Events])

Top 10 Artist Events =
VAR Candidates = ALLSELECTED(Listening[artist])
VAR Ranked = ADDCOLUMNS(Candidates, "@Events", CALCULATE([Total Events]))
RETURN SUMX(
    TOPN(10, Ranked, [@Events], DESC, Listening[artist], ASC),
    [@Events]
)

Top 10 Artist Share =
DIVIDE(
    [Top 10 Artist Events],
    CALCULATE([Total Events], ALLSELECTED(Listening[artist]))
)
```

Top-ten share uses the same selected artist population in numerator and
denominator, retaining date/mode filters. Artist name breaks tied event counts.
Check in Desktop with no selection, one artist (100% if it has events), and
multiple artists; shares must stay between 0 and 100%. These formulas were
reviewed but are not executed by the R regression suite.

## Report pages

**Overview:** cards for Total Events, Listening Hours, Unique Artists and Unique
Tracks. Display units None for exact counts. Monthly combo chart: Dates[Month]
on X, Total Events as columns, Listening Hours on a clearly labelled secondary
axis. Use straight line segments and markers, not smoothing that invents
within-month curvature. Show an annotation for the partial final month.

Slicers: Dates[Year], Dates[Month], Listening[artist], Listening[Listening Mode].
Use dropdowns, search for artists and multi-select for months/artists. Sync
slicers explicitly on intended pages and test the interactions.

**Taste profile:** horizontal artist charts by events and minutes. For tracks,
group by track_key with track/artist tooltips or a one-row-per-key dimension
with a unique display label. Do not group solely by title. Apply Top N = 10 by
the chosen measure and click Apply filter; native Top N may include tied items.
Sort descending. Add concentration and mean/median duration cards.

**Listening habits:** matrix with Dates[Weekday] rows, Listening[hour] columns
and Total Events values. Conditional background from pale to dark green.
Weekly chart uses Dates[Week Start], not Dates[Date]. Include known-flag
percentages and missing-flag counts, not a completion-rate claim.

Palette: columns #1DB954, lines #0B3D2E, white panels, dark text. Label events
and hours separately; dual axes do not imply equal scales.

Methodology note:

> One event is a retained source row with a valid end timestamp, non-empty
> track/artist and positive finite duration in the selected local year.
> Events are not necessarily completed songs. Whole durations are assigned to
> event-end dates/hours; the final observed month may be partial.

## Refresh and validation

1. Run `Rscript R/99_run_pipeline.R`.
2. Refresh in Desktop and clear all filters.
3. Reconcile against `data/processed/summary.csv`.
4. Test a month and an artist selection, then clear both.
5. Save the PBIX locally; never commit the personal-data file.

For the original 2024 input: 13,596 events, 373.3665775 hours, 2,176 artist
names and 4,361 track identities. A screenshot does not prove slicer behaviour.
Use current summary values when changing the input. Calendar periods with no
events do not prove inactivity; the source may have incomplete coverage.
