// Power Query (M) — UCI Online Retail II Cleaning (Power BI Desktop)
let
    Source = Csv.Document(File.Contents("C:\path\to\online_retail_II.csv"), [Delimiter=",", Columns=8, Encoding=65001, QuoteStyle=QuoteStyle.Csv]),
    Headers = Table.PromoteHeaders(Source, [PromoteAllScalars=true]),
    Trimmed = Table.TransformColumns(Headers, {
        {"Invoice", each Text.Trim(_), type text},
        {"StockCode", each Text.Upper(Text.Trim(_)), type text},
        {"Description", each if _ = null or Text.Trim(_) = "" then "UNKNOWN DESCRIPTION" else Text.Trim(_), type text},
        {"Country", each Text.Trim(_), type text}
    }),
    Typed = Table.TransformColumnTypes(Trimmed, {
        {"Quantity", Int64.Type}, {"InvoiceDate", type datetime}, {"Price", type number}, {"Customer ID", type text}
    }),
    Deduped = Table.Distinct(Typed),
    GuestID = Table.ReplaceValue(Deduped, null, "GUEST", Replacer.ReplaceValue, {"Customer ID"}),
    TxnType = Table.AddColumn(GuestID, "transaction_type", each
        if Text.StartsWith([Invoice], "C") then "Cancellation"
        else if [Price] <= 0 or [Quantity] < 0 then "Adjustment"
        else "Sale", type text),
    LineValue = Table.AddColumn(TxnType, "line_value_gbp", each Number.Round([Quantity] * [Price], 2), type number)
in
    LineValue
