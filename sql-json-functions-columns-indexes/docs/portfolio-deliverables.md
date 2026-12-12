# Portfolio Deliverables and Evidence Log

Use this file to document your own test results. Do not invent performance improvements; record measurements from your environment.

## Environment

- SQL Server / Azure SQL version:
- Database compatibility level:
- Tool (SSMS / Azure Data Studio):
- Date tested:
- Dataset row counts:

## JSON function examples

| Function | Business use case | Query/script reference | Notes |
|---|---|---|---|
| ISJSON | Validate incoming payload | 02_json_functions.sql | |
| JSON_VALUE | Extract scalar property | 02_json_functions.sql | |
| JSON_QUERY | Extract object/array | 02_json_functions.sql | |
| OPENJSON | Convert array to rows | 02_json_functions.sql | |
| JSON_MODIFY | Update property | 02_json_functions.sql | |

## Column design decisions

| Column / feature | Data type or definition | Why chosen | Trade-off |
|---|---|---|---|
| OrderPayload | nvarchar(max) | Flexible semi-structured payload | JSON validation/query cost |
| ShippingCity | Persisted computed column | Frequently filtered JSON property | Storage and write maintenance |
| RowVersionValue | rowversion | Optimistic concurrency token | Not a timestamp/date |

## Performance experiment log

| Query | Before logical reads | After logical reads | Before elapsed ms | After elapsed ms | Index/design change |
|---|---:|---:|---:|---:|---|
| Status + date | | | | | |
| Shipping city | | | | | |
| Customer order history | | | | | |

## Execution-plan observations

For each experiment, record:
- Access method (seek, scan, lookup).
- Estimated vs actual rows.
- Key lookup presence.
- Join algorithm.
- Sort/hash operators.
- Warnings, spills, or implicit conversions.
- Whether the index was actually selected.

## Three-minute interview walkthrough

1. Business problem:
2. Data model:
3. JSON strategy:
4. Column and constraint decisions:
5. Index strategy:
6. Performance evidence:
7. Trade-offs and lessons learned:
