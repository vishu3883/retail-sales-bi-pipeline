-- ============================================================
-- Retail Sales BI Pipeline -- Star Schema DDL
-- Author : Viswas Kalyanam
-- GitHub : https://github.com/vishu3883
-- ============================================================

CREATE TABLE dim_products (
    ProductID   INT           PRIMARY KEY,
    ProductName NVARCHAR(100) NOT NULL,
    Category    NVARCHAR(50)  NOT NULL,
    UnitCost    DECIMAL(10,2) NOT NULL,
    ListPrice   DECIMAL(10,2) NOT NULL,
    CreatedAt   DATETIME      DEFAULT GETDATE()
);

CREATE TABLE dim_customers (
    CustomerID   INT           PRIMARY KEY,
    CustomerName NVARCHAR(100) NOT NULL,
    Region       NVARCHAR(50)  NOT NULL,
    Segment      NVARCHAR(50)  NOT NULL,
    City         NVARCHAR(100) NOT NULL,
    CreatedAt    DATETIME      DEFAULT GETDATE()
);

CREATE TABLE dim_date (
    DateKey     INT          PRIMARY KEY,
    FullDate    DATE         NOT NULL,
    Year        INT          NOT NULL,
    Quarter     INT          NOT NULL,
    Month       INT          NOT NULL,
    MonthName   NVARCHAR(20) NOT NULL,
    Week        INT          NOT NULL,
    DayOfWeek   NVARCHAR(15) NOT NULL,
    IsWeekend   BIT          NOT NULL DEFAULT 0
);

CREATE TABLE fact_sales (
    SaleID       INT            PRIMARY KEY,
    DateKey      INT            NOT NULL REFERENCES dim_date(DateKey),
    CustomerID   INT            NOT NULL REFERENCES dim_customers(CustomerID),
    ProductID    INT            NOT NULL REFERENCES dim_products(ProductID),
    Quantity     INT            NOT NULL,
    UnitPrice    DECIMAL(10,2)  NOT NULL,
    Discount     DECIMAL(5,2)   NOT NULL DEFAULT 0,
    Channel      NVARCHAR(30)   NOT NULL,
    Status       NVARCHAR(20)   NOT NULL,
    Region       NVARCHAR(50)   NOT NULL,
    TotalRevenue DECIMAL(12,2)  NOT NULL,
    LoadedAt     DATETIME       DEFAULT GETDATE()
);

-- Performance Indexes
CREATE INDEX idx_fact_sales_date     ON fact_sales(DateKey);
CREATE INDEX idx_fact_sales_customer ON fact_sales(CustomerID);
CREATE INDEX idx_fact_sales_product  ON fact_sales(ProductID);
CREATE INDEX idx_fact_sales_channel  ON fact_sales(Channel);
CREATE INDEX idx_fact_sales_status   ON fact_sales(Status);