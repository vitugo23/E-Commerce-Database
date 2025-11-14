# 🛒 E-Commerce Database System

> A comprehensive database design for an online retail platform

[![SQL Server](https://img.shields.io/badge/SQL_Server-CC2927?logo=microsoftsqlserver&logoColor=white)](https://www.microsoft.com/sql-server)
[![Database Design](https://img.shields.io/badge/Database-Design-blue)](https://github.com/vitugo23/ECommerce-Database)

## 📋 Table of Contents

- [Overview](#overview)
- [Database Schema](#database-schema)
- [Features](#features)
- [Entity Relationship Diagram](#entity-relationship-diagram)
- [Setup Instructions](#setup-instructions)
- [Sample Queries](#sample-queries)
- [Stored Procedures](#stored-procedures)
- [Views](#views)
- [Performance Optimization](#performance-optimization)
- [Technologies Used](#technologies-used)

## 🎯 Overview

This project implements a complete relational database system for an e-commerce platform. It demonstrates advanced SQL concepts including complex relationships, transactions, triggers, stored procedures, and query optimization.

### Key Highlights

- **Normalized Database Design** following 3NF principles
- **Complex Relationships** including many-to-many associations
- **Transaction Management** for order processing
- **Inventory Tracking** with real-time stock updates
- **Customer Analytics** with purchase history and behavior tracking
- **Sales Reporting** with aggregated insights
- **Product Reviews & Ratings** system
- **Shopping Cart** functionality
- **Order Management** with status tracking

## 🗄️ Database Schema

### Core Tables

1. **Customers** - Customer account information
2. **Products** - Product catalog
3. **Categories** - Product categorization
4. **Orders** - Order header information
5. **OrderDetails** - Individual items in orders
6. **ShoppingCart** - Active shopping cart items
7. **Reviews** - Product reviews and ratings
8. **Inventory** - Product stock levels
9. **Suppliers** - Product suppliers
10. **PaymentMethods** - Customer payment information
11. **Addresses** - Customer shipping/billing addresses
12. **Wishlist** - Customer wishlists

### Database Statistics

- **12 Tables** with normalized structure
- **50+ Sample Records** across all tables
- **15+ Complex Queries** demonstrating SQL capabilities
- **8 Stored Procedures** for business logic
- **6 Views** for reporting and analytics
- **Multiple Triggers** for data integrity
- **Optimized Indexes** for performance

## ✨ Features

### Customer Management
- Customer registration and profile management
- Multiple address support (shipping/billing)
- Payment method storage
- Order history tracking
- Wishlist functionality

### Product Catalog
- Hierarchical category structure
- Product attributes (name, description, price, SKU)
- Product images and details
- Stock level tracking
- Supplier information

### Shopping & Orders
- Shopping cart management
- Order placement with transaction support
- Order status tracking (Pending, Processing, Shipped, Delivered, Cancelled)
- Order total calculation with tax
- Multi-item orders

### Reviews & Ratings
- Customer product reviews
- 5-star rating system
- Review date tracking
- Average rating calculation

### Analytics & Reporting
- Sales by category
- Top selling products
- Customer lifetime value
- Revenue reports
- Inventory status
- Low stock alerts

## 📊 Entity Relationship Diagram

```
┌─────────────────┐         ┌─────────────────┐
│   Customers     │         │   Categories    │
├─────────────────┤         ├─────────────────┤
│ CustomerID (PK) │         │ CategoryID (PK) │
│ FirstName       │         │ CategoryName    │
│ LastName        │         │ Description     │
│ Email           │         │ ParentCategory  │
│ Phone           │         └─────────────────┘
│ DateRegistered  │                  │
└─────────────────┘                  │ 1:N
        │                            ▼
        │ 1:N                ┌─────────────────┐
        │                    │    Products     │
        ▼                    ├─────────────────┤
┌─────────────────┐         │ ProductID (PK)  │
│   Addresses     │         │ ProductName     │
├─────────────────┤         │ CategoryID (FK) │
│ AddressID (PK)  │         │ SupplierID (FK) │
│ CustomerID (FK) │         │ Price           │
│ AddressType     │         │ Description     │
│ Street          │         │ SKU             │
│ City, State     │         │ DateAdded       │
└─────────────────┘         └─────────────────┘
        │                            │
        │                            │ N:M
        │                            ▼
┌─────────────────┐         ┌─────────────────┐
│   Orders        │◄────────│  OrderDetails   │
├─────────────────┤         ├─────────────────┤
│ OrderID (PK)    │         │ OrderDetailID   │
│ CustomerID (FK) │         │ OrderID (FK)    │
│ OrderDate       │         │ ProductID (FK)  │
│ ShipAddressID   │         │ Quantity        │
│ Status          │         │ UnitPrice       │
│ TotalAmount     │         │ Subtotal        │
└─────────────────┘         └─────────────────┘
        │
        │ 1:N
        ▼
┌─────────────────┐         ┌─────────────────┐
│ ShoppingCart    │         │    Reviews      │
├─────────────────┤         ├─────────────────┤
│ CartID (PK)     │         │ ReviewID (PK)   │
│ CustomerID (FK) │         │ ProductID (FK)  │
│ ProductID (FK)  │         │ CustomerID (FK) │
│ Quantity        │         │ Rating          │
│ DateAdded       │         │ ReviewText      │
└─────────────────┘         │ ReviewDate      │
                            └─────────────────┘
┌─────────────────┐
│   Inventory     │         ┌─────────────────┐
├─────────────────┤         │   Suppliers     │
│ InventoryID (PK)│         ├─────────────────┤
│ ProductID (FK)  │         │ SupplierID (PK) │
│ QuantityInStock │         │ SupplierName    │
│ ReorderLevel    │         │ ContactName     │
│ LastRestocked   │         │ Email, Phone    │
└─────────────────┘         └─────────────────┘
```

## 🚀 Setup Instructions

### Prerequisites

- **SQL Server** 2019 or later (Express, Developer, or Enterprise)
- **SQL Server Management Studio (SSMS)** or Azure Data Studio
- Basic SQL knowledge

### Installation Steps

#### 1. Create the Database

```bash
# Clone the repository
git clone https://github.com/vitugo23/ECommerce-Database.git
cd ECommerce-Database
```

#### 2. Execute SQL Scripts in Order

Open SQL Server Management Studio and run these scripts in sequence:

```sql
-- 1. Create database
USE master;
GO
CREATE DATABASE ECommerceDB;
GO
USE ECommerceDB;
GO

-- 2. Run schema creation
:r schema.sql

-- 3. Insert sample data
:r sample-data.sql

-- 4. Create stored procedures
:r stored-procedures.sql

-- 5. Create views
:r views.sql

-- 6. Create triggers
:r triggers.sql

-- 7. Create indexes
:r indexes.sql
```

Or run all at once:
```bash
sqlcmd -S localhost -d master -i setup.sql
```

#### 3. Verify Installation

```sql
-- Check all tables exist
SELECT TABLE_NAME 
FROM INFORMATION_SCHEMA.TABLES 
WHERE TABLE_TYPE = 'BASE TABLE';

-- Verify data
SELECT 
    (SELECT COUNT(*) FROM Customers) AS Customers,
    (SELECT COUNT(*) FROM Products) AS Products,
    (SELECT COUNT(*) FROM Orders) AS Orders;
```

## 📝 Sample Queries

### Basic Queries

#### Get All Products with Category Information
```sql
SELECT 
    p.ProductID,
    p.ProductName,
    c.CategoryName,
    p.Price,
    p.SKU
FROM Products p
INNER JOIN Categories c ON p.CategoryID = c.CategoryID
ORDER BY c.CategoryName, p.ProductName;
```

#### Get Customer Order History
```sql
SELECT 
    o.OrderID,
    o.OrderDate,
    o.Status,
    o.TotalAmount,
    COUNT(od.OrderDetailID) AS TotalItems
FROM Orders o
INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
WHERE o.CustomerID = 1
GROUP BY o.OrderID, o.OrderDate, o.Status, o.TotalAmount
ORDER BY o.OrderDate DESC;
```

### Intermediate Queries

#### Top 10 Best-Selling Products
```sql
SELECT TOP 10
    p.ProductID,
    p.ProductName,
    SUM(od.Quantity) AS TotalUnitsSold,
    SUM(od.Subtotal) AS TotalRevenue,
    AVG(r.Rating) AS AvgRating
FROM Products p
INNER JOIN OrderDetails od ON p.ProductID = od.ProductID
LEFT JOIN Reviews r ON p.ProductID = r.ProductID
GROUP BY p.ProductID, p.ProductName
ORDER BY TotalUnitsSold DESC;
```

#### Customer Lifetime Value (CLV)
```sql
SELECT 
    c.CustomerID,
    c.FirstName + ' ' + c.LastName AS CustomerName,
    COUNT(DISTINCT o.OrderID) AS TotalOrders,
    SUM(o.TotalAmount) AS LifetimeValue,
    AVG(o.TotalAmount) AS AvgOrderValue,
    MAX(o.OrderDate) AS LastOrderDate
FROM Customers c
LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
GROUP BY c.CustomerID, c.FirstName, c.LastName
ORDER BY LifetimeValue DESC;
```

### Advanced Queries

#### Products Running Low on Stock
```sql
SELECT 
    p.ProductID,
    p.ProductName,
    i.QuantityInStock,
    i.ReorderLevel,
    s.SupplierName,
    s.Email AS SupplierEmail
FROM Products p
INNER JOIN Inventory i ON p.ProductID = i.ProductID
INNER JOIN Suppliers s ON p.SupplierID = s.SupplierID
WHERE i.QuantityInStock <= i.ReorderLevel
ORDER BY (i.ReorderLevel - i.QuantityInStock) DESC;
```

#### Monthly Sales Report with Year-over-Year Comparison
```sql
WITH MonthlySales AS (
    SELECT 
        YEAR(OrderDate) AS Year,
        MONTH(OrderDate) AS Month,
        SUM(TotalAmount) AS MonthlyRevenue,
        COUNT(OrderID) AS OrderCount
    FROM Orders
    WHERE Status NOT IN ('Cancelled')
    GROUP BY YEAR(OrderDate), MONTH(OrderDate)
)
SELECT 
    curr.Year,
    curr.Month,
    DATENAME(MONTH, DATEFROMPARTS(curr.Year, curr.Month, 1)) AS MonthName,
    curr.MonthlyRevenue AS CurrentYearRevenue,
    prev.MonthlyRevenue AS PreviousYearRevenue,
    curr.MonthlyRevenue - ISNULL(prev.MonthlyRevenue, 0) AS RevenueDifference,
    CASE 
        WHEN prev.MonthlyRevenue IS NULL THEN 0
        ELSE CAST((curr.MonthlyRevenue - prev.MonthlyRevenue) * 100.0 / prev.MonthlyRevenue AS DECIMAL(10,2))
    END AS YoYGrowthPercent
FROM MonthlySales curr
LEFT JOIN MonthlySales prev 
    ON curr.Month = prev.Month 
    AND curr.Year = prev.Year + 1
ORDER BY curr.Year DESC, curr.Month DESC;
```

#### Customer Segmentation (RFM Analysis)
```sql
WITH CustomerRFM AS (
    SELECT 
        c.CustomerID,
        c.FirstName + ' ' + c.LastName AS CustomerName,
        DATEDIFF(DAY, MAX(o.OrderDate), GETDATE()) AS Recency,
        COUNT(o.OrderID) AS Frequency,
        SUM(o.TotalAmount) AS MonetaryValue
    FROM Customers c
    LEFT JOIN Orders o ON c.CustomerID = o.CustomerID
    GROUP BY c.CustomerID, c.FirstName, c.LastName
),
RFMScores AS (
    SELECT 
        *,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY MonetaryValue ASC) AS M_Score
    FROM CustomerRFM
)
SELECT 
    CustomerID,
    CustomerName,
    Recency,
    Frequency,
    MonetaryValue,
    R_Score,
    F_Score,
    M_Score,
    (R_Score + F_Score + M_Score) AS RFM_Total,
    CASE 
        WHEN (R_Score + F_Score + M_Score) >= 13 THEN 'VIP'
        WHEN (R_Score + F_Score + M_Score) >= 10 THEN 'Loyal'
        WHEN (R_Score + F_Score + M_Score) >= 7 THEN 'Potential'
        ELSE 'At Risk'
    END AS CustomerSegment
FROM RFMScores
ORDER BY RFM_Total DESC;
```

## 🔧 Stored Procedures

### sp_PlaceOrder
Creates a new order from shopping cart items

```sql
EXEC sp_PlaceOrder 
    @CustomerID = 1, 
    @ShippingAddressID = 1;
```

### sp_AddToCart
Adds or updates product quantity in shopping cart

```sql
EXEC sp_AddToCart 
    @CustomerID = 1, 
    @ProductID = 5, 
    @Quantity = 2;
```

### sp_UpdateOrderStatus
Updates order status with validation

```sql
EXEC sp_UpdateOrderStatus 
    @OrderID = 1, 
    @NewStatus = 'Shipped';
```

### sp_GetProductDetails
Returns comprehensive product information

```sql
EXEC sp_GetProductDetails @ProductID = 1;
```

### sp_AddProductReview
Adds a customer review for a product

```sql
EXEC sp_AddProductReview 
    @ProductID = 1, 
    @CustomerID = 1, 
    @Rating = 5, 
    @ReviewText = 'Excellent product!';
```

## 📊 Views

### vw_ProductCatalog
Complete product listing with all details
```sql
SELECT * FROM vw_ProductCatalog;
```

### vw_OrderSummary
Order summary with customer and product information
```sql
SELECT * FROM vw_OrderSummary WHERE CustomerID = 1;
```

### vw_LowStockProducts
Products that need reordering
```sql
SELECT * FROM vw_LowStockProducts;
```

### vw_CustomerOrderStats
Customer purchase statistics
```sql
SELECT * FROM vw_CustomerOrderStats ORDER BY TotalSpent DESC;
```

### vw_MonthlySalesReport
Monthly aggregated sales data
```sql
SELECT * FROM vw_MonthlySalesReport 
WHERE Year = YEAR(GETDATE());
```

### vw_TopRatedProducts
Products sorted by average rating
```sql
SELECT TOP 10 * FROM vw_TopRatedProducts;
```

## ⚡ Performance Optimization

### Indexes Created

```sql
-- Primary Keys (Clustered Indexes automatically created)
-- Foreign Keys indexed for JOIN performance
CREATE INDEX IX_Orders_CustomerID ON Orders(CustomerID);
CREATE INDEX IX_Orders_OrderDate ON Orders(OrderDate);
CREATE INDEX IX_OrderDetails_ProductID ON OrderDetails(ProductID);
CREATE INDEX IX_Products_CategoryID ON Products(CategoryID);
CREATE INDEX IX_Reviews_ProductID ON Reviews(ProductID);
CREATE INDEX IX_ShoppingCart_CustomerID ON ShoppingCart(CustomerID);

-- Composite indexes for common queries
CREATE INDEX IX_Orders_Status_Date ON Orders(Status, OrderDate);
CREATE INDEX IX_Products_Category_Price ON Products(CategoryID, Price);
```

### Query Optimization Tips

1. **Use appropriate indexes** on foreign keys and frequently queried columns
2. **Avoid SELECT *** - specify only needed columns
3. **Use JOINs instead of subqueries** when possible
4. **Leverage CTEs** for complex queries
5. **Partition large tables** by date for better performance
6. **Regular index maintenance** - rebuild fragmented indexes

## 🛠️ Technologies Used

- **SQL Server** - Relational database management system
- **T-SQL** - Query language and stored procedures
- **Database Design** - Normalization, ERD, relationships
- **Indexing** - Performance optimization
- **Triggers** - Data integrity and automation
- **Views** - Data abstraction and reporting
- **Transactions** - ACID compliance

## 📈 Skills Demonstrated

```
✓ Database Design & Normalization    ✓ Complex JOINs (INNER, LEFT, RIGHT)
✓ Entity Relationship Diagrams       ✓ Aggregate Functions (SUM, COUNT, AVG)
✓ Primary & Foreign Keys              ✓ Subqueries & CTEs
✓ Stored Procedures                   ✓ Window Functions (NTILE, ROW_NUMBER)
✓ Views & Materialized Views          ✓ Triggers (AFTER, INSTEAD OF)
✓ Transactions & ACID Properties      ✓ Query Optimization
✓ Index Design & Performance          ✓ Data Analysis & Reporting
```

## 📞 Contact

**Victor Torres**
- GitHub: [@vitugo23](https://github.com/vitugo23)
- LinkedIn: [Your LinkedIn](https://linkedin.com/in/yourprofile)
- Email: your.email@example.com

---

**Part of my SQL Portfolio** | [View Other Projects](https://github.com/vitugo23)
