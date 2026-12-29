# SQL Hands-On Practice Portfolio
## Mastering JSON Functions, Columns, and Indexes

A practical SQL Server / Azure SQL Database portfolio designed to build skills through repeatable exercises and a realistic e-commerce dataset.

## Learning outcomes

By completing this portfolio, you will be able to:

- Store and validate JSON documents in `nvarchar(max)` columns.
- Extract scalar values with `JSON_VALUE`.
- Extract objects and arrays with `JSON_QUERY`.
- Shred JSON arrays and objects with `OPENJSON`.
- Update JSON documents with `JSON_MODIFY`.
- Add and alter columns safely using appropriate data types, defaults, and constraints.
- Create and evaluate computed columns, including persisted computed columns.
- Design clustered, nonclustered, covering, filtered, and columnstore indexes.
- Compare query performance using execution plans and `SET STATISTICS IO, TIME ON`.

## Platform

The scripts target SQL Server 2017+ and Azure SQL Database. Some optional features may vary by platform/version. Run the scripts in order in a non-production database.

## Folder structure

```text
sql-json-functions-columns-indexes/
├── README.md |
├── docs/
│   ├── practice-checklist.md
│   └── portfolio-deliverables.md
└── sql/
    ├── 01_setup_and_seed.sql
    ├── 02_json_functions.sql
    ├── 03_columns_and_computed_columns.sql
    ├── 04_indexes_and_performance.sql
    └── 05_capstone_challenge.sql
```

## Quick start

1. Open SSMS or Azure Data Studio.
2. Run `sql/01_setup_and_seed.sql` to create the `SqlPracticePortfolio` database and sample tables.
3. Select that database.
4. Run scripts 02–05 in order.
5. Complete the exercises in `docs/practice-checklist.md`.
6. Record your execution plans, logical reads, elapsed time, and design decisions in `docs/portfolio-deliverables.md`.

> The setup script creates a database. If you do not have permission to create databases, create an empty practice database yourself and remove the `CREATE DATABASE` section.

## Important compatibility notes

- `JSON_VALUE`, `JSON_QUERY`, `JSON_MODIFY`, `ISJSON`, and `OPENJSON` require SQL Server 2016+; `OPENJSON` requires database compatibility level 130 or higher.
- The scripts use broadly supported SQL Server JSON syntax and avoid newer JSON construction functions.
- `PERSISTED` computed columns and indexes on computed columns have determinism, precision, and required `SET` option considerations. Test in your target environment.
- Columnstore indexes are included as an optional analytical exercise. They are not automatically better for small transactional tables.
- Azure SQL Database manages the underlying operating system and SQL Server engine. Some instance-level features available on SQL Server VM are not available in Azure SQL Database.

## Suggested study schedule

- Session 1: Setup, JSON validation, and scalar extraction.
- Session 2: JSON arrays, `OPENJSON`, and `JSON_MODIFY`.
- Session 3: Column design, constraints, defaults, and computed columns.
- Session 4: Index types, execution plans, and performance comparison.
- Session 5: Capstone, documentation, and interview explanation.
