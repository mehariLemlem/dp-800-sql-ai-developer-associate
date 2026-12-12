# Practice Checklist

## JSON functions

- [ ] Validate documents with `ISJSON`.
- [ ] Extract scalar values with `JSON_VALUE`.
- [ ] Extract nested objects and arrays with `JSON_QUERY`.
- [ ] Expand arrays using `OPENJSON`.
- [ ] Use `OPENJSON ... WITH` to apply a relational schema.
- [ ] Update JSON using `JSON_MODIFY`.
- [ ] Handle missing properties and NULL values.
- [ ] Compare JSON attributes with normalized relational columns.

## Columns and schema design

- [ ] Choose appropriate `int`, `bigint`, `varchar`, `nvarchar`, `date`, `datetime2`, `decimal`, and `bit` types.
- [ ] Explain NULL vs NOT NULL.
- [ ] Add DEFAULT, CHECK, UNIQUE, and FOREIGN KEY constraints.
- [ ] Add a column to an existing populated table safely.
- [ ] Backfill a new column and validate before enforcing NOT NULL.
- [ ] Create a computed column.
- [ ] Create a persisted computed column from JSON.
- [ ] Explain `rowversion` and why it is not a date/time value.

## Indexes and performance

- [ ] Identify clustered vs nonclustered indexes.
- [ ] Create a covering index using INCLUDE.
- [ ] Create a filtered index.
- [ ] Index a computed column.
- [ ] Read an actual execution plan.
- [ ] Compare logical reads using STATISTICS IO.
- [ ] Compare CPU and elapsed time using STATISTICS TIME.
- [ ] Explain key lookups, scans, seeks, and residual predicates.
- [ ] Explain index maintenance overhead.
- [ ] Explain rowstore vs columnstore.

## Portfolio evidence

- [ ] Save scripts with comments.
- [ ] Save before/after execution-plan screenshots.
- [ ] Record logical reads and elapsed time.
- [ ] Document index rationale and trade-offs.
- [ ] Include a short architecture diagram or schema diagram.
- [ ] Explain the project in a 3-minute interview walkthrough.
