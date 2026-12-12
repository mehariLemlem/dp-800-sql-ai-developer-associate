/*
  03 - Column design and computed columns
  Topics: data types, NULLability, defaults, constraints, ALTER TABLE,
          computed columns, persisted computed columns, rowversion.
*/
USE SqlPracticePortfolio;
GO

-- 1. Inspect column metadata.
SELECT
    TABLE_SCHEMA,
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE,
    COLUMN_DEFAULT
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'dbo'
  AND TABLE_NAME IN ('Customers','Orders','OrderItems')
ORDER BY TABLE_NAME, ORDINAL_POSITION;
GO

-- 2. Add a column with a default.
ALTER TABLE dbo.Customers
ADD PreferredContactMethod varchar(20) NOT NULL
    CONSTRAINT DF_Customers_PreferredContactMethod DEFAULT ('Email');
GO

-- 3. Add a nullable column, populate it, then make it NOT NULL.
ALTER TABLE dbo.Customers
ADD CustomerSegment varchar(20) NULL;
GO

UPDATE dbo.Customers
SET CustomerSegment =
    CASE
        WHEN CreditLimit >= 5000 THEN 'Premium'
        WHEN CreditLimit >= 2000 THEN 'Standard'
        ELSE 'Basic'
    END
WHERE CustomerSegment IS NULL;
GO

ALTER TABLE dbo.Customers
ALTER COLUMN CustomerSegment varchar(20) NOT NULL;
GO

-- 4. Add a CHECK constraint.
ALTER TABLE dbo.Customers
ADD CONSTRAINT CK_Customers_Segment
CHECK (CustomerSegment IN ('Premium','Standard','Basic'));
GO

-- 5. Add a computed column.
ALTER TABLE dbo.Customers
ADD FullName AS (FirstName + N' ' + LastName);
GO

-- 6. Add a persisted computed column derived from JSON.
ALTER TABLE dbo.Orders
ADD ShippingCity AS
    CONVERT(nvarchar(50), JSON_VALUE(OrderPayload, '$.shipping.city')) PERSISTED;
GO

ALTER TABLE dbo.Orders
ADD LoyaltyTier AS
    CONVERT(nvarchar(20), JSON_VALUE(OrderPayload, '$.customer.loyaltyTier')) PERSISTED;
GO

-- 7. Query computed columns.
SELECT OrderID, ShippingCity, LoyaltyTier, TotalAmount
FROM dbo.Orders
WHERE ShippingCity = N'Phoenix'
ORDER BY OrderDate DESC;
GO

-- 8. Compare rowversion values.
SELECT TOP (10) OrderID, RowVersionValue
FROM dbo.Orders
ORDER BY OrderID;
GO

/*
  Exercises:
  A. Add a nullable column named SalesChannel.
  B. Backfill it with Web, Mobile, or Store based on OrderID.
  C. Add a DEFAULT constraint for future rows.
  D. Add a CHECK constraint for the allowed channel values.
  E. Create a computed column for CustomerEmailDomain in Customers.
  F. Explain the difference between a computed column and a stored column.
  G. Explain when PERSISTED is useful and what storage cost it adds.
*/
