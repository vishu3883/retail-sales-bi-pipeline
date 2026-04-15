-- ============================================================
-- Retail Sales BI Pipeline -- Analytical Queries
-- Author : Viswas Kalyanam
-- GitHub : https://github.com/vishu3883
-- ============================================================

-- 1. Monthly Revenue Trend with YoY Comparison
SELECT
    d.Year, d.Month, d.MonthName,
    SUM(f.TotalRevenue) AS TotalRevenue,
    LAG(SUM(f.TotalRevenue), 12) OVER (ORDER BY d.Year, d.Month) AS PrevYearRevenue,
    ROUND(
        (SUM(f.TotalRevenue) - LAG(SUM(f.TotalRevenue),12) OVER (ORDER BY d.Year, d.Month))
        / NULLIF(LAG(SUM(f.TotalRevenue),12) OVER (ORDER BY d.Year, d.Month), 0) * 100
    , 2) AS YoY_Growth_Pct
FROM fact_sales f
JOIN dim_date d ON f.DateKey = d.DateKey
WHERE f.Status = 'Completed'
GROUP BY d.Year, d.Month, d.MonthName
ORDER BY d.Year, d.Month;

-- 2. Top 10 Products by Revenue
SELECT TOP 10
    p.ProductName, p.Category,
    SUM(f.TotalRevenue) AS TotalRevenue,
    SUM(f.Quantity)     AS UnitsSold,
    AVG(f.Discount)*100 AS AvgDiscount_Pct
FROM fact_sales f
JOIN dim_products p ON f.ProductID = p.ProductID
WHERE f.Status = 'Completed'
GROUP BY p.ProductName, p.Category
ORDER BY TotalRevenue DESC;

-- 3. Revenue by Region and Channel
SELECT
    f.Region, f.Channel,
    SUM(f.TotalRevenue)          AS TotalRevenue,
    COUNT(DISTINCT f.CustomerID) AS UniqueCustomers,
    SUM(f.Quantity)              AS TotalUnits
FROM fact_sales f
WHERE f.Status = 'Completed'
GROUP BY f.Region, f.Channel
ORDER BY f.Region, TotalRevenue DESC;

-- 4. Customer RFM Segmentation
WITH rfm AS (
    SELECT
        c.CustomerID, c.CustomerName, c.Segment,
        MAX(d.FullDate)               AS LastOrderDate,
        COUNT(DISTINCT f.SaleID)      AS Frequency,
        SUM(f.TotalRevenue)           AS Monetary,
        DATEDIFF(DAY, MAX(d.FullDate), GETDATE()) AS Recency_Days
    FROM fact_sales f
    JOIN dim_customers c ON f.CustomerID = c.CustomerID
    JOIN dim_date      d ON f.DateKey    = d.DateKey
    WHERE f.Status = 'Completed'
    GROUP BY c.CustomerID, c.CustomerName, c.Segment
)
SELECT *,
    CASE
        WHEN Recency_Days <= 30  AND Frequency >= 10 THEN 'Champion'
        WHEN Recency_Days <= 60  AND Frequency >= 5  THEN 'Loyal'
        WHEN Recency_Days <= 90                      THEN 'At Risk'
        ELSE 'Lost'
    END AS RFM_Segment
FROM rfm
ORDER BY Monetary DESC;

-- 5. Return Rate by Category
SELECT
    p.Category,
    COUNT(CASE WHEN f.Status = 'Completed' THEN 1 END) AS Completed,
    COUNT(CASE WHEN f.Status = 'Returned'  THEN 1 END) AS Returned,
    ROUND(
        COUNT(CASE WHEN f.Status = 'Returned' THEN 1 END) * 100.0
        / NULLIF(COUNT(*), 0)
    , 2) AS ReturnRate_Pct
FROM fact_sales f
JOIN dim_products p ON f.ProductID = p.ProductID
GROUP BY p.Category
ORDER BY ReturnRate_Pct DESC;

-- 6. Data Quality Audit
SELECT 'fact_sales',    'NullRevenue',     COUNT(*) FROM fact_sales  WHERE TotalRevenue IS NULL
UNION ALL
SELECT 'fact_sales',    'ZeroQuantity',    COUNT(*) FROM fact_sales  WHERE Quantity <= 0
UNION ALL
SELECT 'fact_sales',    'DuplicateSaleID', COUNT(*) - COUNT(DISTINCT SaleID) FROM fact_sales
UNION ALL
SELECT 'dim_products',  'NullCategory',    COUNT(*) FROM dim_products  WHERE Category IS NULL
UNION ALL
SELECT 'dim_customers', 'NullRegion',      COUNT(*) FROM dim_customers WHERE Region IS NULL;