// Paste into Power Query Advanced Editor; replace the path with your local CSV.
let
    Source = Csv.Document(
        File.Contents("C:/PATH/TO/data/processed/listening_history.csv"),
        [Delimiter=",", Encoding=65001, QuoteStyle=QuoteStyle.Csv]
    ),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Missing = Table.ReplaceValue(Headers, "", null, Replacer.ReplaceValue,
        {"album", "track_uri", "skipped", "offline"}),
    Typed = Table.TransformColumnTypes(Missing, {
        {"played_at_utc", type datetimezone}, {"played_at", type datetimezone},
        {"date", type date}, {"month", type date}, {"week", type date},
        {"year", Int64.Type}, {"hour", Int64.Type}, {"ms_played", Int64.Type},
        {"minutes_played", type number}, {"weekday", type text},
        {"track", type text}, {"artist", type text}, {"album", type text},
        {"track_uri", type text}, {"track_key", type text},
        {"skipped", type logical}, {"offline", type logical}
    }, "en-US"),
    Mode = Table.AddColumn(Typed, "Listening Mode",
        each if [offline] = null then "Unknown"
             else if [offline] then "Offline" else "Online", type text)
in
    Mode
