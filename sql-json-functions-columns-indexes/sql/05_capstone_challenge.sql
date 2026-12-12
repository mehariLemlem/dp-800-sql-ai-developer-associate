/*
  05 - Capstone challenge: E-commerce order analytics
  Complete the TODOs before reviewing the portfolio README.
*/
USE SqlPracticePortfolio;
GO

/*
Business scenario:
An e-commerce team stores order details in relational columns and a JSON payload.
The BI team needs customer, shipping, product, and order-status analytics.
The workload includes:
  - Searching orders by status and date.
  - Filtering orders by shipping city and loyalty tier.
  - Expanding nested order-item arrays.
  - Producing daily sales and customer summaries.
  - Supporting repeatable data-quality checks.
*/

-- Challenge 1: JSON extraction
-- TODO: Return OrderID, customer name, loyalty tier, shipping city, and expedited flag.

-- Challenge 2: JSON array expansion
-- TODO: Expand items for the first 100 orders using OPENJSON WITH.
-- Return OrderID, SKU, product, quantity, unit price, and calculated line total.

-- Challenge 3: Data quality
-- TODO: Return orders with missing customer name, missing shipping city,
--       or invalid/missing items array. Explain how you define "missing".

-- Challenge 4: Column design
-- TODO: Add a SalesChannel column with a safe migration sequence:
--       add nullable -> backfill -> validate -> enforce NOT NULL -> default/check.

-- Challenge 5: Computed columns
-- TODO: Add persisted computed columns for a frequently filtered JSON property.
--       Explain determinism, storage, and maintenance implications.

-- Challenge 6: Index design
-- TODO: Design one index for status/date reporting and one for shipping-city reporting.
--       Avoid duplicate or redundant indexes.

-- Challenge 7: Performance evidence
-- TODO: Capture actual execution plans and STATISTICS IO/TIME for:
--       a) status + date query
--       b) shipping city query
--       c) customer order-history query
--       Record logical reads, CPU time, elapsed time, and row counts.

-- Challenge 8: BI deliverable
-- TODO: Write a query that returns monthly sales by shipping city and loyalty tier.
--       Include order count, total sales, and average order amount.

-- Challenge 9: Design review
-- Answer:
--   1. Which fields belong in relational columns, and which are suitable for JSON?
--   2. Which JSON attributes deserve computed columns and indexes?
--   3. What is the trade-off between flexibility and queryability?
--   4. How would you handle schema evolution in incoming JSON?
--   5. Which indexes would you avoid, and why?
