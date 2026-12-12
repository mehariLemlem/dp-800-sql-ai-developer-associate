/*
  02 - SQL Server JSON functions
  Functions: ISJSON, JSON_VALUE, JSON_QUERY, OPENJSON, JSON_MODIFY
*/
USE SqlPracticePortfolio;
GO

-- 1. Validate JSON documents.
SELECT OrderID, ISJSON(OrderPayload) AS IsValidJson
FROM dbo.Orders
WHERE OrderID <= 10;
GO

-- 2. Extract scalar values with JSON_VALUE.
SELECT
    OrderID,
    JSON_VALUE(OrderPayload, '$.customer.name') AS CustomerName,
    JSON_VALUE(OrderPayload, '$.customer.loyaltyTier') AS LoyaltyTier,
    JSON_VALUE(OrderPayload, '$.shipping.city') AS ShippingCity,
    JSON_VALUE(OrderPayload, '$.shipping.expedited') AS IsExpedited
FROM dbo.Orders
WHERE OrderID <= 20;
GO

-- 3. Extract an object or array with JSON_QUERY.
SELECT
    OrderID,
    JSON_QUERY(OrderPayload, '$.customer') AS CustomerObject,
    JSON_QUERY(OrderPayload, '$.items') AS ItemsArray
FROM dbo.Orders
WHERE OrderID <= 10;
GO

-- 4. Shred a JSON array with OPENJSON.
SELECT
    o.OrderID,
    j.SKU,
    j.ProductName,
    j.Quantity,
    j.UnitPrice
FROM dbo.Orders AS o
CROSS APPLY OPENJSON(o.OrderPayload, '$.items')
WITH
(
    SKU         varchar(30)    '$.sku',
    ProductName nvarchar(100)  '$.product',
    Quantity    int            '$.quantity',
    UnitPrice   decimal(10,2)  '$.unitPrice'
) AS j
WHERE o.OrderID <= 10;
GO

-- 5. Inspect JSON properties as key/value rows.
SELECT
    o.OrderID,
    p.[key],
    p.[value],
    p.[type]
FROM dbo.Orders AS o
CROSS APPLY OPENJSON(o.OrderPayload, '$.shipping') AS p
WHERE o.OrderID = 1;
GO

-- 6. Update a JSON scalar with JSON_MODIFY.
-- Demonstration uses a variable so the source data is not changed.
DECLARE @Payload nvarchar(max);

SELECT @Payload = OrderPayload
FROM dbo.Orders
WHERE OrderID = 1;

SELECT
    @Payload AS OriginalPayload,
    JSON_MODIFY(@Payload, '$.shipping.city', N'Chandler') AS UpdatedPayload;
GO

-- 7. Add a property that does not currently exist.
DECLARE @Payload2 nvarchar(max);

SELECT @Payload2 = OrderPayload
FROM dbo.Orders
WHERE OrderID = 2;

SELECT JSON_MODIFY(@Payload2, '$.customer.vip', CAST(1 AS bit)) AS PayloadWithVipFlag;
GO

-- 8. Aggregate business information from JSON.
SELECT
    JSON_VALUE(OrderPayload, '$.shipping.city') AS ShippingCity,
    COUNT(*) AS OrderCount,
    SUM(TotalAmount) AS TotalSales
FROM dbo.Orders
GROUP BY JSON_VALUE(OrderPayload, '$.shipping.city')
ORDER BY TotalSales DESC;
GO

/*
  Exercises:
  A. Return orders shipped to Phoenix.
  B. Return orders where customer loyalty tier is Gold.
  C. Expand every item in the first 25 orders and calculate line value.
  D. Add a trackingCode property to one payload using JSON_MODIFY.
  E. Find malformed JSON after deliberately inserting a bad document into a
     separate test table (do not disable the Orders JSON CHECK constraint).
*/
