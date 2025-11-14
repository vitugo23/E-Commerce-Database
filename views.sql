-- ================================================
-- E-Commerce Database - Views
-- Author: Victor Torres
-- Description: Views for reporting and data analysis
-- ================================================

USE ECommerceDB;
GO

-- ================================================
-- View: Product Catalog with Full Details
-- Description: Complete product listing with category and inventory
-- ================================================
CREATE OR ALTER VIEW vw_ProductCatalog AS
SELECT 
    p.ProductID,
    p.ProductName,
    p.SKU,
    p.Price,
    p.Description,
    c.CategoryName,
    c.ParentCategoryID,
    s.SupplierName,
    i.QuantityInStock,
    i.ReorderLevel,
    CASE 
        WHEN i.QuantityInStock = 0 THEN 'Out of Stock'
        WHEN i.QuantityInStock <= i.ReorderLevel THEN 'Low Stock'
        ELSE 'In Stock'
    END AS StockStatus,
    AVG(CAST(r.Rating AS FLOAT)) AS AvgRating,
    COUNT(DISTINCT r.ReviewID) AS ReviewCount,
    p.DateAdded,
    p.IsActive
FROM Products p
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
LEFT JOIN Suppliers s ON p.SupplierID = s.SupplierID
LEFT JOIN Inventory i ON p.ProductID = i.ProductID
LEFT JOIN Reviews r ON p.ProductID = r.ProductID
GROUP BY p.ProductID, p.ProductName, p.SKU, p.Price, p.Description,
         c.CategoryName, c.ParentCategoryID, s.SupplierName,
         i.QuantityInStock, i.ReorderLevel, p.DateAdded, p.IsActive;
GO

-- ================================================
-- View: Order Summary
-- Description: Complete order information with customer details
-- ================================================
CREATE OR ALTER VIEW vw_OrderSummary AS
SELECT 
    o.OrderID,
    o.OrderDate,
    o.Status,
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    c.Email AS CustomerEmail,
    a.Street + ', ' + a.City + ', ' + a.State + ' ' + a.ZipCode AS ShippingAddress,
    o.SubTotal,
    o.TaxAmount,
    o.ShippingCost,
    o.TotalAmount,
    COUNT(DISTINCT od.OrderDetailID) AS TotalItems,
    SUM(od.Quantity) AS TotalUnits,
    o.ShippedDate,
    o.DeliveredDate
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
INNER JOIN Addresses a ON o.ShippingAddressID = a.AddressID
LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID, o.OrderDate, o.Status, c.CustomerID,
         c.FirstName, c.LastName, c.Email,
         a.Street, a.City, a.State, a.ZipCode,
         o.SubTotal, o.TaxAmount, o.ShippingCost, o.TotalAmount,
         o.ShippedDate, o.DeliveredDate;
GO

-- ================================================
-- View: Customer Order Statistics
-- Description: Customer lifetime value and purchase metrics
-- ================================================
CREATE OR ALTER VIEW vw_CustomerOrderStats AS
SELECT 
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    c.Email,
    c.DateRegistered,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    ISNULL(SUM(o.TotalAmount), 0) AS TotalSpent,
    ISNULL(AVG(o.TotalAmount), 0) AS AvgOrderValue,
    MAX(o.OrderDate) AS LastOrderDate,
    DATEDIFF(DAY, MAX(o.OrderDate), GETDATE()) AS DaysSinceLastOrder,
    COUNT(DISTINCT sc.ProductID) AS ItemsInCart,
    COUNT(DISTINCT w.ProductID) AS ItemsInWishlist
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
LEFT JOIN ShoppingCart sc ON c.CustomerID = sc.CustomerID
LEFT JOIN Wishlist w ON c.CustomerID = w.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName, c.Email, c.DateRegistered;
GO

-- ================================================
-- View: Monthly Sales Report
-- Description: Aggregated sales data by month
-- ================================================
CREATE OR ALTER VIEW vw_MonthlySalesReport AS
SELECT 
    YEAR(o.OrderDate) AS Year,
    MONTH(o.OrderDate) AS Month,
    DATENAME(MONTH, o.OrderDate) AS MonthName,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.SubTotal) AS TotalRevenue,
    SUM(o.TaxAmount) AS TotalTax,
    SUM(o.ShippingCost) AS TotalShipping,
    SUM(o.TotalAmount) AS GrandTotal,
    AVG(o.TotalAmount) AS AvgOrderValue,
    COUNT(DISTINCT o.CustomerID) AS UniqueCustomers
FROM Orders o
WHERE o.Status NOT IN ('Cancelled')
GROUP BY YEAR(o.OrderDate), MONTH(o.OrderDate), DATENAME(MONTH, o.OrderDate);
GO

-- ================================================
-- View: Top Rated Products
-- Description: Products sorted by average rating
-- ================================================
CREATE OR ALTER VIEW vw_TopRatedProducts AS
SELECT 
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.Price,
    AVG(CAST(r.Rating AS FLOAT)) AS AvgRating,
    COUNT(r.ReviewID) AS ReviewCount,
    SUM(CASE WHEN r.IsVerifiedPurchase = 1 THEN 1 ELSE 0 END) AS VerifiedReviews,
    i.QuantityInStock
FROM Products p
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
INNER JOIN Reviews r ON p.ProductID = r.ProductID
LEFT JOIN Inventory i ON p.ProductID = i.ProductID
WHERE p.IsActive = 1
GROUP BY p.ProductID, p.ProductName, c.CategoryName, p.Price, i.QuantityInStock
HAVING COUNT(r.ReviewID) >= 1;
GO

-- ================================================
-- View: Low Stock Products Alert
-- Description: Products that need reordering
-- ================================================
CREATE OR ALTER VIEW vw_LowStockProducts AS
SELECT 
    p.ProductID,
    p.ProductName,
    p.SKU,
    c.CategoryName,
    i.QuantityInStock,
    i.ReorderLevel,
    (i.ReorderLevel - i.QuantityInStock) AS UnitsNeeded,
    s.SupplierName,
    s.Email AS SupplierEmail,
    s.Phone AS SupplierPhone,
    i.LastRestocked,
    DATEDIFF(DAY, i.LastRestocked, GETDATE()) AS DaysSinceRestock
FROM Products p
INNER JOIN Inventory i ON p.ProductID = i.ProductID
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
LEFT JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE i.QuantityInStock <= i.ReorderLevel
  AND p.IsActive = 1;
GO

-- ================================================
-- View: Product Sales Performance
-- Description: Sales metrics for each product
-- ================================================
CREATE OR ALTER VIEW vw_ProductSalesPerformance AS
SELECT 
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.Price,
    COUNT(DISTINCT od.OrderID) AS TimesOrdered,
    SUM(od.Quantity) AS TotalUnitsSold,
    SUM(od.Subtotal) AS TotalRevenue,
    AVG(od.UnitPrice) AS AvgSellingPrice,
    MAX(o.OrderDate) AS LastSoldDate,
    i.QuantityInStock AS CurrentStock
FROM Products p
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
LEFT JOIN OrderDetails od ON p.ProductID = od.ProductID
LEFT JOIN Orders o ON od.OrderID = o.OrderID AND o.Status NOT IN ('Cancelled')
LEFT JOIN Inventory i ON p.ProductID = i.ProductID
WHERE p.IsActive = 1
GROUP BY p.ProductID, p.ProductName, c.CategoryName, p.Price, i.QuantityInStock;
GO

-- ================================================
-- View: Sales by Category
-- Description: Revenue breakdown by product category
-- ================================================
CREATE OR ALTER VIEW vw_SalesByCategory AS
SELECT 
    c.CategoryID,
    c.CategoryName,
    COUNT(DISTINCT p.ProductID) AS ProductCount,
    COUNT(DISTINCT od.OrderID) AS OrderCount,
    SUM(od.Quantity) AS TotalUnitsSold,
    SUM(od.Subtotal) AS TotalRevenue,
    AVG(od.UnitPrice) AS AvgPrice
FROM Categories c
INNER JOIN Products p ON c.CategoryID = p.CategoryID
LEFT JOIN OrderDetails od ON p.ProductID = od.ProductID
LEFT JOIN Orders o ON od.OrderID = o.OrderID AND o.Status NOT IN ('Cancelled')
GROUP BY c.CategoryID, c.CategoryName;
GO

-- ================================================
-- View: Recent Orders Dashboard
-- Description: Latest orders with key information
-- ================================================
CREATE OR ALTER VIEW vw_RecentOrders AS
SELECT TOP 100
    o.OrderID,
    o.OrderDate,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    o.Status,
    o.TotalAmount,
    COUNT(DISTINCT od.ProductID) AS ItemTypes,
    SUM(od.Quantity) AS TotalItems,
    DATEDIFF(HOUR, o.OrderDate, GETDATE()) AS HoursSinceOrder
FROM Orders o
INNER JOIN Customers c ON o.CustomerID = c.CustomerID
LEFT JOIN OrderDetails od ON o.OrderID = od.OrderID
GROUP BY o.OrderID, o.OrderDate, c.FirstName, c.LastName, o.Status, o.TotalAmount
ORDER BY o.OrderDate DESC;
GO

-- ================================================
-- View: Customer Segmentation
-- Description: RFM (Recency, Frequency, Monetary) analysis
-- ================================================
CREATE OR ALTER VIEW vw_CustomerSegmentation AS
WITH CustomerRFM AS (
    SELECT 
        c.CustomerID,
        c.FirstName + ' ' + c.LastName AS CustomerName,
        DATEDIFF(DAY, MAX(o.OrderDate), GETDATE()) AS Recency,
        COUNT(o.OrderID) AS Frequency,
        ISNULL(SUM(o.TotalAmount), 0) AS MonetaryValue
    FROM Customers c
    LEFT JOIN Orders o ON c.CustomerID = o.CustomerID AND o.Status NOT IN ('Cancelled')
    GROUP BY c.CustomerID, c.FirstName, c.LastName
)
SELECT 
    CustomerID,
    CustomerName,
    Recency AS DaysSinceLastOrder,
    Frequency AS TotalOrders,
    MonetaryValue AS TotalSpent,
    CASE 
        WHEN Frequency >= 10 AND MonetaryValue >= 5000 THEN 'VIP'
        WHEN Frequency >= 5 AND MonetaryValue >= 2000 THEN 'Loyal'
        WHEN Frequency >= 2 AND MonetaryValue >= 500 THEN 'Regular'
        WHEN Frequency >= 1 THEN 'New'
        ELSE 'Inactive'
    END AS CustomerSegment,
    CASE 
        WHEN Recency <= 30 THEN 'Active'
        WHEN Recency <= 90 THEN 'At Risk'
        ELSE 'Lost'
    END AS ActivityStatus
FROM CustomerRFM;
GO

PRINT 'Views created successfully!';
GO
