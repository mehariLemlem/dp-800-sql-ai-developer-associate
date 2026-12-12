/*
  04 - Indexes and performance
  Topics: clustered, nonclustered, covering, filtered, computed-column indexes,
          columnstore overview, execution plans, logical reads.
*/
USE SqlPracticePortfolio;
GO

-- Enable actual execution plan in SSMS (Ctrl+M) before running comparisons.
SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- 1. Baseline query: inspect plan and logical reads before adding the index.
SELECT OrderID, CustomerID, OrderDate, TotalAmount
FROM dbo.Orders
WHERE OrderStatus = 'Pending'
  AND OrderDate >= DATEADD(day, -90, SYSUTCDATETIME())
ORDER BY OrderDate DESC;
GO

-- 2. Nonclustered index with INCLUDE columns (covering-index example).
CREATE NONCLUSTERED INDEX IX_Orders_Status_OrderDate
ON dbo.Orders (OrderStatus, OrderDate DESC)
INCLUDE (CustomerID, TotalAmount);
GO

-- Run the same query again and compare the execution plan and STATISTICS IO/TIME.
SELECT OrderID, CustomerID, OrderDate, TotalAmount
FROM dbo.Orders
WHERE OrderStatus = 'Pending'
  AND OrderDate >= DATEADD(day, -90, SYSUTCDATETIME())
ORDER BY OrderDate DESC;
GO

-- 3. Filtered index for a frequently queried subset.
CREATE NONCLUSTERED INDEX IX_Orders_Pending_OrderDate
ON dbo.Orders (OrderDate DESC)
INCLUDE (CustomerID, TotalAmount)
WHERE OrderStatus = 'Pending';
GO

-- 4. Index a computed column derived from JSON.
CREATE NONCLUSTERED INDEX IX_Orders_ShippingCity
ON dbo.Orders (ShippingCity)
INCLUDE (OrderDate, TotalAmount);
GO

SELECT OrderID, OrderDate, TotalAmount
FROM dbo.Orders
WHERE ShippingCity = N'Phoenix'
ORDER BY OrderDate DESC;
GO

-- 5. Index foreign-key/join columns where useful.
CREATE NONCLUSTERED INDEX IX_Orders_CustomerID
ON dbo.Orders (CustomerID)
INCLUDE (OrderDate, OrderStatus, TotalAmount);
GO

CREATE NONCLUSTERED INDEX IX_OrderItems_OrderID
ON dbo.OrderItems (OrderID)
INCLUDE (ProductSKU, Quantity, UnitPrice);
GO

-- 6. Review index metadata.
SELECT
    OBJECT_SCHEMA_NAME(i.object_id) AS SchemaName,
    OBJECT_NAME(i.object_id) AS TableName,
    i.name AS IndexName,
    i.type_desc AS IndexType,
    i.is_unique,
    i.is_primary_key,
    i.has_filter,
    i.filter_definition
FROM sys.indexes AS i
WHERE i.object_id IN
(
    OBJECT_ID('dbo.Customers'),
    OBJECT_ID('dbo.Orders'),
    OBJECT_ID('dbo.OrderItems')
)
  AND i.index_id > 0
ORDER BY TableName, IndexName;
GO

-- 7. Review index usage statistics (counters reset after service restart/failover
--    and may not be available or comparable across every environment).
SELECT
    OBJECT_NAME(s.object_id) AS TableName,
    i.name AS IndexName,
    s.user_seeks,
    s.user_scans,
    s.user_lookups,
    s.user_updates
FROM sys.dm_db_index_usage_stats AS s
JOIN sys.indexes AS i
  ON s.object_id = i.object_id
 AND s.index_id = i.index_id
WHERE s.database_id = DB_ID()
  AND s.object_id IN
  (
      OBJECT_ID('dbo.Customers'),
      OBJECT_ID('dbo.Orders'),
      OBJECT_ID('dbo.OrderItems')
  )
ORDER BY TableName, IndexName;
GO

-- 8. Optional analytical exercise: create a columnstore index on a reporting copy.
--    Run only after considering workload, table size, and platform support.
DROP TABLE IF EXISTS dbo.OrderItems_Analytics;
SELECT OrderID, ProductSKU, ProductName, Quantity, UnitPrice
INTO dbo.OrderItems_Analytics
FROM dbo.OrderItems;
GO

CREATE CLUSTERED COLUMNSTORE INDEX CCI_OrderItems_Analytics
ON dbo.OrderItems_Analytics;
GO

SELECT ProductName, SUM(Quantity) AS UnitsSold,
       SUM(Quantity * UnitPrice) AS SalesAmount
FROM dbo.OrderItems_Analytics
GROUP BY ProductName;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

/*
  Exercises:
  A. Compare query plan and logical reads before/after IX_Orders_Status_OrderDate.
  B. Explain why key-column order matters in a composite index.
  C. Explain why INCLUDE columns can reduce key lookups.
  D. Compare the filtered index with the general composite index.
  E. Find indexes with high update counts and low read counts.
  F. Explain why too many indexes can slow INSERT, UPDATE, and DELETE.
  G. Explain rowstore vs columnstore and OLTP vs analytical workloads.
*/
