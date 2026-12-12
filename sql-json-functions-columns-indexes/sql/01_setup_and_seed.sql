/*
  01 - Setup and seed
  Target: SQL Server 2017+ / Azure SQL Database
  Run in a development or practice environment only.
*/

-- Create a dedicated practice database if it does not already exist.
IF DB_ID(N'SqlPracticePortfolio') IS NULL
BEGIN
    CREATE DATABASE SqlPracticePortfolio;
END;
GO

USE SqlPracticePortfolio;
GO

-- Clean up objects so this script can be rerun.
DROP TABLE IF EXISTS dbo.OrderItems;
DROP TABLE IF EXISTS dbo.Orders;
DROP TABLE IF EXISTS dbo.Customers;
GO

CREATE TABLE dbo.Customers
(
    CustomerID       int IDENTITY(1,1) NOT NULL,
    FirstName        nvarchar(60) NOT NULL,
    LastName         nvarchar(60) NOT NULL,
    Email            nvarchar(255) NOT NULL,
    CreatedAt        datetime2(0) NOT NULL
        CONSTRAINT DF_Customers_CreatedAt DEFAULT SYSUTCDATETIME(),
    IsActive         bit NOT NULL
        CONSTRAINT DF_Customers_IsActive DEFAULT (1),
    CreditLimit      decimal(12,2) NULL,
    CONSTRAINT PK_Customers PRIMARY KEY CLUSTERED (CustomerID),
    CONSTRAINT UQ_Customers_Email UNIQUE (Email),
    CONSTRAINT CK_Customers_CreditLimit
        CHECK (CreditLimit IS NULL OR CreditLimit >= 0)
);
GO

CREATE TABLE dbo.Orders
(
    OrderID          int IDENTITY(1,1) NOT NULL,
    CustomerID       int NOT NULL,
    OrderDate        datetime2(0) NOT NULL,
    OrderStatus      varchar(20) NOT NULL,
    TotalAmount      decimal(12,2) NOT NULL,
    OrderPayload     nvarchar(max) NULL,
    CreatedAt        datetime2(0) NOT NULL
        CONSTRAINT DF_Orders_CreatedAt DEFAULT SYSUTCDATETIME(),
    RowVersionValue  rowversion,
    CONSTRAINT PK_Orders PRIMARY KEY CLUSTERED (OrderID),
    CONSTRAINT FK_Orders_Customers FOREIGN KEY (CustomerID)
        REFERENCES dbo.Customers(CustomerID),
    CONSTRAINT CK_Orders_Status
        CHECK (OrderStatus IN ('Pending','Processing','Shipped','Delivered','Cancelled')),
    CONSTRAINT CK_Orders_TotalAmount CHECK (TotalAmount >= 0),
    CONSTRAINT CK_Orders_Json CHECK (OrderPayload IS NULL OR ISJSON(OrderPayload) = 1)
);
GO

-- One row per order line. This supports JSON-to-relational comparison exercises.
CREATE TABLE dbo.OrderItems
(
    OrderItemID      int IDENTITY(1,1) NOT NULL,
    OrderID          int NOT NULL,
    ProductSKU       varchar(30) NOT NULL,
    ProductName      nvarchar(100) NOT NULL,
    Quantity         int NOT NULL,
    UnitPrice        decimal(10,2) NOT NULL,
    CONSTRAINT PK_OrderItems PRIMARY KEY CLUSTERED (OrderItemID),
    CONSTRAINT FK_OrderItems_Orders FOREIGN KEY (OrderID)
        REFERENCES dbo.Orders(OrderID),
    CONSTRAINT CK_OrderItems_Quantity CHECK (Quantity > 0),
    CONSTRAINT CK_OrderItems_UnitPrice CHECK (UnitPrice >= 0)
);
GO

-- Seed customers.
INSERT dbo.Customers
    (FirstName, LastName, Email, CreditLimit)
VALUES
    (N'Alice', N'Johnson', N'alice.johnson@example.com', 5000.00),
    (N'Bob', N'Smith', N'bob.smith@example.com', 2500.00),
    (N'Carla', N'Garcia', N'carla.garcia@example.com', 7500.00),
    (N'David', N'Chen', N'david.chen@example.com', 1000.00),
    (N'Emma', N'Brown', N'emma.brown@example.com', NULL);
GO

-- Generate 5,000 orders with valid JSON payloads.
;WITH N AS
(
    SELECT TOP (5000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects AS a
    CROSS JOIN sys.all_objects AS b
)
INSERT dbo.Orders
    (CustomerID, OrderDate, OrderStatus, TotalAmount, OrderPayload)
SELECT
    ((n - 1) % 5) + 1,
    DATEADD(day, -((n - 1) % 730), SYSUTCDATETIME()),
    CASE (n % 5)
        WHEN 0 THEN 'Pending'
        WHEN 1 THEN 'Processing'
        WHEN 2 THEN 'Shipped'
        WHEN 3 THEN 'Delivered'
        ELSE 'Cancelled'
    END,
    CONVERT(decimal(12,2), 25.00 + ((n * 17) % 200000) / 100.0),
    CONCAT(
        N'{"customer":{"name":"',
        CASE ((n - 1) % 5) + 1
            WHEN 1 THEN N'Alice Johnson'
            WHEN 2 THEN N'Bob Smith'
            WHEN 3 THEN N'Carla Garcia'
            WHEN 4 THEN N'David Chen'
            ELSE N'Emma Brown'
        END,
        N'","loyaltyTier":"',
        CASE WHEN n % 3 = 0 THEN N'Gold' WHEN n % 3 = 1 THEN N'Silver' ELSE N'Bronze' END,
        N'"},"shipping":{"city":"',
        CASE WHEN n % 4 = 0 THEN N'Phoenix'
             WHEN n % 4 = 1 THEN N'Tempe'
             WHEN n % 4 = 2 THEN N'Scottsdale'
             ELSE N'Mesa' END,
        N'","expedited":',
        CASE WHEN n % 2 = 0 THEN N'true' ELSE N'false' END,
        N'},"items":[{"sku":"SKU-',
        RIGHT(CONCAT('000', CONVERT(varchar(10), n % 50)), 3),
        N'","product":"',
        CASE WHEN n % 2 = 0 THEN N'Laptop' ELSE N'Monitor' END,
        N'","quantity":',
        CONVERT(nvarchar(10), (n % 4) + 1),
        N',"unitPrice":',
        CONVERT(nvarchar(30), CONVERT(decimal(10,2), 25.00 + (n % 500))),
        N'}]}'
    )
FROM N;
GO

-- Seed a normalized subset of order lines for comparison with JSON.
INSERT dbo.OrderItems (OrderID, ProductSKU, ProductName, Quantity, UnitPrice)
SELECT TOP (1000)
    o.OrderID,
    'SKU-' + RIGHT('000' + CONVERT(varchar(10), o.OrderID % 50), 3),
    CASE WHEN o.OrderID % 2 = 0 THEN N'Laptop' ELSE N'Monitor' END,
    (o.OrderID % 4) + 1,
    CONVERT(decimal(10,2), 25.00 + (o.OrderID % 500))
FROM dbo.Orders AS o
ORDER BY o.OrderID;
GO

SELECT
    (SELECT COUNT(*) FROM dbo.Customers) AS CustomerCount,
    (SELECT COUNT(*) FROM dbo.Orders) AS OrderCount,
    (SELECT COUNT(*) FROM dbo.OrderItems) AS OrderItemCount;
GO

-- Sanity check: all populated payloads should be valid JSON.
SELECT COUNT(*) AS InvalidJsonCount
FROM dbo.Orders
WHERE OrderPayload IS NOT NULL
  AND ISJSON(OrderPayload) <> 1;
GO
