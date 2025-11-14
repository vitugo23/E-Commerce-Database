-- ================================================
-- E-Commerce Database - Complex Queries
-- Author: Victor Torres
-- Description: Advanced SQL queries demonstrating various techniques
-- ================================================

USE ECommerceDB;
GO

PRINT '========================================';
PRINT 'Running Complex Queries...';
PRINT '========================================';
PRINT '';

-- ================================================
-- Query 1: Top 10 Best-Selling Products with Performance Metrics
-- Demonstrates: JOINs, Aggregation, Subqueries
-- ================================================
PRINT '1. Top 10 Best-Selling Products';
PRINT '--------------------';

SELECT TOP 10
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    SUM(od.Quantity) AS TotalUnitsSold,
    COUNT(DISTINCT od.OrderID) AS NumberOfOrders,
    SUM(od.Subtotal) AS TotalRevenue,
    AVG(od.UnitPrice) AS AvgSellingPrice,
    AVG(CAST(r.Rating AS FLOAT)) AS AvgRating,
    COUNT(DISTINCT r.ReviewID) AS ReviewCount
FROM Products p
INNER JOIN OrderDetails od ON p.ProductID = od.ProductID
INNER JOIN Orders o ON od.OrderID = o.OrderID
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
LEFT JOIN Reviews r ON p.ProductID = r.ProductID
WHERE o.Status NOT IN ('Cancelled')
GROUP BY p.ProductID, p.ProductName, c.CategoryName
ORDER BY TotalUnitsSold DESC, TotalRevenue DESC;
GO

PRINT '';

-- ================================================
-- Query 2: Customer Lifetime Value with Rankings
-- Demonstrates: Window Functions, NTILE, Rankings
-- ================================================
PRINT '2. Customer Lifetime Value Analysis';
PRINT '--------------------';

WITH CustomerMetrics AS (
    SELECT 
        c.CustomerID,
        c.FirstName + ' ' + c.LastName AS CustomerName,
        c.Email,
        COUNT(DISTINCT o.OrderID) AS TotalOrders,
        ISNULL(SUM(o.TotalAmount), 0) AS LifetimeValue,
        ISNULL(AVG(o.TotalAmount), 0) AS AvgOrderValue,
        MAX(o.OrderDate) AS LastOrderDate,
        DATEDIFF(DAY, c.DateRegistered, GETDATE()) AS CustomerAgeDays
    FROM Customers c
    LEFT JOIN Orders o ON c.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
    GROUP BY c.CustomerID, c.FirstName, c.LastName, c.Email, c.DateRegistered
)
SELECT 
    CustomerID,
    CustomerName,
    Email,
    TotalOrders,
    CAST(LifetimeValue AS DECIMAL(10,2)) AS LifetimeValue,
    CAST(AvgOrderValue AS DECIMAL(10,2)) AS AvgOrderValue,
    LastOrderDate,
    CustomerAgeDays,
    NTILE(4) OVER (ORDER BY LifetimeValue DESC) AS ValueQuartile,
    RANK() OVER (ORDER BY LifetimeValue DESC) AS CustomerRank,
    PERCENT_RANK() OVER (ORDER BY LifetimeValue DESC) AS PercentileRank
FROM CustomerMetrics
WHERE TotalOrders > 0
ORDER BY LifetimeValue DESC;
GO

PRINT '';

-- ================================================
-- Query 3: Monthly Sales Trends with Year-over-Year Comparison
-- Demonstrates: CTEs, Self-Joins, Date Functions
-- ================================================
PRINT '3. Monthly Sales Trends (Year-over-Year)';
PRINT '--------------------';

WITH MonthlySales AS (
    SELECT 
        YEAR(OrderDate) AS OrderYear,
        MONTH(OrderDate) AS OrderMonth,
        DATENAME(MONTH, OrderDate) AS MonthName,
        COUNT(DISTINCT OrderID) AS OrderCount,
        SUM(TotalAmount) AS MonthlyRevenue
    FROM Orders
    WHERE Status NOT IN ('Cancelled')
    GROUP BY YEAR(OrderDate), MONTH(OrderDate), DATENAME(MONTH, OrderDate)
)
SELECT 
    curr.OrderYear,
    curr.OrderMonth,
    curr.MonthName,
    curr.OrderCount AS CurrentYearOrders,
    CAST(curr.MonthlyRevenue AS DECIMAL(10,2)) AS CurrentYearRevenue,
    prev.OrderCount AS PreviousYearOrders,
    CAST(ISNULL(prev.MonthlyRevenue, 0) AS DECIMAL(10,2)) AS PreviousYearRevenue,
    CAST(curr.MonthlyRevenue - ISNULL(prev.MonthlyRevenue, 0) AS DECIMAL(10,2)) AS RevenueDifference,
    CASE 
        WHEN prev.MonthlyRevenue IS NULL OR prev.MonthlyRevenue = 0 THEN NULL
        ELSE CAST((curr.MonthlyRevenue - prev.MonthlyRevenue) * 100.0 / prev.MonthlyRevenue AS DECIMAL(10,2))
    END AS YoYGrowthPercent
FROM MonthlySales curr
LEFT JOIN MonthlySales prev 
    ON curr.OrderMonth = prev.OrderMonth 
    AND curr.OrderYear = prev.OrderYear + 1
ORDER BY curr.OrderYear DESC, curr.OrderMonth DESC;
GO

PRINT '';

-- ================================================
-- Query 4: Product Recommendation (Frequently Bought Together)
-- Demonstrates: Self-Joins, Aggregation, Co-occurrence Analysis
-- ================================================
PRINT '4. Frequently Bought Together (Product ID = 1)';
PRINT '--------------------';

DECLARE @ProductID INT = 1;

WITH ProductPairs AS (
    SELECT 
        od1.ProductID AS Product1,
        od2.ProductID AS Product2,
        COUNT(DISTINCT od1.OrderID) AS TimesBoughtTogether
    FROM OrderDetails od1
    INNER JOIN OrderDetails od2 ON od1.OrderID = od2.OrderID
    WHERE od1.ProductID <> od2.ProductID
      AND od1.ProductID = @ProductID
    GROUP BY od1.ProductID, od2.ProductID
)
SELECT TOP 5
    pp.Product2 AS RecommendedProductID,
    p.ProductName,
    c.CategoryName,
    p.Price,
    pp.TimesBoughtTogether,
    AVG(CAST(r.Rating AS FLOAT)) AS AvgRating
FROM ProductPairs pp
INNER JOIN Products p ON pp.Product2 = p.ProductID
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
LEFT JOIN Reviews r ON p.ProductID = r.ProductID
GROUP BY pp.Product2, p.ProductName, c.CategoryName, p.Price, pp.TimesBoughtTogether
ORDER BY pp.TimesBoughtTogether DESC, AvgRating DESC;
GO

PRINT '';

-- ================================================
-- Query 5: Inventory Turnover Analysis
-- Demonstrates: Calculations, Date Math, Business Metrics
-- ================================================
PRINT '5. Inventory Turnover Analysis';
PRINT '--------------------';

WITH ProductSales AS (
    SELECT 
        od.ProductID,
        SUM(od.Quantity) AS TotalSold,
        MIN(o.OrderDate) AS FirstSale,
        MAX(o.OrderDate) AS LastSale,
        DATEDIFF(DAY, MIN(o.OrderDate), MAX(o.OrderDate)) AS SalesPeriodDays
    FROM OrderDetails od
    INNER JOIN Orders o ON od.OrderID = o.OrderID
    WHERE o.Status NOT IN ('Cancelled')
    GROUP BY od.ProductID
),
InventoryMetrics AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        c.CategoryName,
        i.QuantityInStock,
        ps.TotalSold,
        ps.SalesPeriodDays,
        CASE 
            WHEN ps.SalesPeriodDays > 0 
            THEN CAST(ps.TotalSold * 30.0 / ps.SalesPeriodDays AS DECIMAL(10,2))
            ELSE 0 
        END AS AvgMonthlySales,
        CASE 
            WHEN ps.TotalSold > 0 AND ps.SalesPeriodDays > 0
            THEN CAST(i.QuantityInStock * ps.SalesPeriodDays * 1.0 / ps.TotalSold AS DECIMAL(10,2))
            ELSE NULL 
        END AS DaysOfStockRemaining,
        CASE 
            WHEN ps.TotalSold > 0 AND i.QuantityInStock > 0 AND ps.SalesPeriodDays > 0
            THEN CAST(ps.TotalSold * 365.0 / (ps.SalesPeriodDays * i.QuantityInStock) AS DECIMAL(10,2))
            ELSE NULL 
        END AS InventoryTurnoverRatio
    FROM Products p
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID
    INNER JOIN Inventory i ON p.ProductID = i.ProductID
    LEFT JOIN ProductSales ps ON p.ProductID = ps.ProductID
    WHERE p.IsActive = 1
)
SELECT 
    ProductID,
    ProductName,
    CategoryName,
    QuantityInStock,
    TotalSold,
    SalesPeriodDays,
    AvgMonthlySales,
    DaysOfStockRemaining,
    InventoryTurnoverRatio
FROM InventoryMetrics
ORDER BY 
    CASE WHEN InventoryTurnoverRatio IS NULL THEN 1 ELSE 0 END,
    InventoryTurnoverRatio DESC;
GO

PRINT '';

-- ================================================
-- Query 6: Customer Cohort Analysis
-- Demonstrates: Date Bucketing, Cohort Analysis
-- ================================================
PRINT '6. Customer Cohort Analysis by Registration Month';
PRINT '--------------------';

WITH CustomerCohorts AS (
    SELECT 
        DATEFROMPARTS(YEAR(DateRegistered), MONTH(DateRegistered), 1) AS CohortMonth,
        CustomerID
    FROM Customers
),
CohortMetrics AS (
    SELECT 
        cc.CohortMonth,
        COUNT(DISTINCT cc.CustomerID) AS CustomersInCohort,
        COUNT(DISTINCT o.CustomerID) AS CustomersWhoPurchased,
        COUNT(DISTINCT o.OrderID) AS TotalOrders,
        ISNULL(SUM(o.TotalAmount), 0) AS TotalRevenue
    FROM CustomerCohorts cc
    LEFT JOIN Orders o ON cc.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
    GROUP BY cc.CohortMonth
)
SELECT 
    FORMAT(CohortMonth, 'yyyy-MM') AS CohortMonth,
    CustomersInCohort,
    CustomersWhoPurchased,
    CAST(CustomersWhoPurchased * 100.0 / CustomersInCohort AS DECIMAL(5,2)) AS ConversionRate,
    TotalOrders,
    CAST(TotalRevenue AS DECIMAL(10,2)) AS TotalRevenue,
    CASE 
        WHEN CustomersWhoPurchased > 0 
        THEN CAST(TotalRevenue / CustomersWhoPurchased AS DECIMAL(10,2))
        ELSE 0 
    END AS RevenuePerBuyer
FROM CohortMetrics
ORDER BY CohortMonth DESC;
GO

PRINT '';

-- ================================================
-- Query 7: Product Performance by Category with Benchmarks
-- Demonstrates: Window Functions, Aggregation, Comparisons
-- ================================================
PRINT '7. Product Performance vs Category Average';
PRINT '--------------------';

WITH ProductPerformance AS (
    SELECT 
        p.ProductID,
        p.ProductName,
        c.CategoryID,
        c.CategoryName,
        COUNT(DISTINCT od.OrderID) AS TimesOrdered,
        SUM(od.Quantity) AS UnitsSold,
        SUM(od.Subtotal) AS Revenue
    FROM Products p
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID
    LEFT JOIN OrderDetails od ON p.ProductID = od.ProductID
    LEFT JOIN Orders o ON od.OrderID = o.OrderID AND o.Status NOT IN ('Cancelled')
    GROUP BY p.ProductID, p.ProductName, c.CategoryID, c.CategoryName
)
SELECT 
    ProductName,
    CategoryName,
    UnitsSold,
    CAST(Revenue AS DECIMAL(10,2)) AS Revenue,
    CAST(AVG(CAST(Revenue AS FLOAT)) OVER (PARTITION BY CategoryID) AS DECIMAL(10,2)) AS CategoryAvgRevenue,
    CAST(Revenue - AVG(CAST(Revenue AS FLOAT)) OVER (PARTITION BY CategoryID) AS DECIMAL(10,2)) AS DifferenceFromAvg,
    RANK() OVER (PARTITION BY CategoryID ORDER BY Revenue DESC) AS RankInCategory,
    CAST(PERCENT_RANK() OVER (PARTITION BY CategoryID ORDER BY Revenue DESC) AS DECIMAL(5,4)) AS PercentileInCategory
FROM ProductPerformance
WHERE UnitsSold IS NOT NULL
ORDER BY CategoryName, Revenue DESC;
GO

PRINT '';

-- ================================================
-- Query 8: Customer Churn Prediction Indicators
-- Demonstrates: Complex Date Logic, Risk Scoring
-- ================================================
PRINT '8. Customer Churn Risk Analysis';
PRINT '--------------------';

WITH OrderDates AS (
    SELECT 
        c.CustomerID,
        c.FirstName,
        c.LastName,
        c.Email,
        o.OrderID,
        o.OrderDate,
        o.TotalAmount,
        LAG(o.OrderDate) OVER (PARTITION BY c.CustomerID ORDER BY o.OrderDate) AS PreviousOrderDate
    FROM Customers c
    LEFT JOIN Orders o ON c.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
),
CustomerActivity AS (
    SELECT 
        CustomerID,
        FirstName + ' ' + LastName AS CustomerName,
        Email,
        COUNT(OrderID) AS TotalOrders,
        MAX(OrderDate) AS LastOrderDate,
        DATEDIFF(DAY, MAX(OrderDate), GETDATE()) AS DaysSinceLastOrder,
        SUM(TotalAmount) AS TotalSpent,
        AVG(DATEDIFF(DAY, PreviousOrderDate, OrderDate)) AS AvgDaysBetweenOrders
    FROM OrderDates
    GROUP BY CustomerID, FirstName, LastName, Email
)
SELECT 
    CustomerID,
    CustomerName,
    Email,
    TotalOrders,
    LastOrderDate,
    DaysSinceLastOrder,
    CAST(TotalSpent AS DECIMAL(10,2)) AS TotalSpent,
    CAST(ISNULL(AvgDaysBetweenOrders, 0) AS DECIMAL(10,2)) AS AvgDaysBetweenOrders,
    CASE 
        WHEN TotalOrders = 0 THEN 'Never Purchased'
        WHEN DaysSinceLastOrder > 180 THEN 'High Risk'
        WHEN DaysSinceLastOrder > 90 THEN 'Medium Risk'
        WHEN DaysSinceLastOrder > 60 THEN 'Low Risk'
        ELSE 'Active'
    END AS ChurnRisk,
    CASE 
        WHEN DaysSinceLastOrder > ISNULL(AvgDaysBetweenOrders * 2, 90) AND TotalOrders > 1 THEN 'Alert'
        ELSE 'OK'
    END AS UnusualInactivity
FROM CustomerActivity
ORDER BY DaysSinceLastOrder DESC, TotalSpent DESC;
GO

PRINT '';

-- ================================================
-- Query 9: Revenue Attribution by Marketing Channel (Simulated)
-- Demonstrates: CASE statements, Complex Aggregation
-- ================================================
PRINT '9. Revenue Analysis by Customer Email Domain';
PRINT '--------------------';

WITH CustomerDomain AS (
    SELECT 
        c.CustomerID,
        SUBSTRING(c.Email, CHARINDEX('@', c.Email) + 1, LEN(c.Email)) AS EmailDomain
    FROM Customers c
)
SELECT 
    cd.EmailDomain,
    COUNT(DISTINCT c.CustomerID) AS TotalCustomers,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    CAST(SUM(o.TotalAmount) AS DECIMAL(10,2)) AS TotalRevenue,
    CAST(AVG(o.TotalAmount) AS DECIMAL(10,2)) AS AvgOrderValue,
    CAST(SUM(o.TotalAmount) * 100.0 / SUM(SUM(o.TotalAmount)) OVER () AS DECIMAL(5,2)) AS RevenuePercentage
FROM CustomerDomain cd
INNER JOIN Customers c ON cd.CustomerID = c.CustomerID
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
GROUP BY cd.EmailDomain
HAVING COUNT(DISTINCT o.OrderID) > 0
ORDER BY TotalRevenue DESC;
GO

PRINT '';

-- ================================================
-- Query 10: Complex Order Fulfillment Analysis
-- Demonstrates: Multiple CTEs, Complex Date Calculations
-- ================================================
PRINT '10. Order Fulfillment Time Analysis';
PRINT '--------------------';

WITH OrderTimeline AS (
    SELECT 
        o.OrderID,
        o.OrderDate,
        o.ShippedDate,
        o.DeliveredDate,
        o.Status,
        DATEDIFF(HOUR, o.OrderDate, ISNULL(o.ShippedDate, GETDATE())) AS HoursToShip,
        DATEDIFF(HOUR, o.ShippedDate, ISNULL(o.DeliveredDate, GETDATE())) AS HoursInTransit,
        DATEDIFF(HOUR, o.OrderDate, ISNULL(o.DeliveredDate, GETDATE())) AS TotalFulfillmentHours
    FROM Orders o
    WHERE o.Status NOT IN ('Cancelled', 'Pending')
)
SELECT 
    Status,
    COUNT(*) AS OrderCount,
    CAST(AVG(HoursToShip) AS DECIMAL(10,2)) AS AvgHoursToShip,
    CAST(AVG(HoursInTransit) AS DECIMAL(10,2)) AS AvgHoursInTransit,
    CAST(AVG(TotalFulfillmentHours) AS DECIMAL(10,2)) AS AvgTotalHours,
    MIN(TotalFulfillmentHours) AS FastestFulfillment,
    MAX(TotalFulfillmentHours) AS SlowestFulfillment
FROM OrderTimeline
GROUP BY Status
ORDER BY Status;
GO

PRINT '';
PRINT '========================================';
PRINT 'All queries executed successfully!';
PRINT '========================================';
