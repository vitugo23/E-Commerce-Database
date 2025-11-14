-- ================================================
-- E-Commerce Database Schema
-- Author: Victor Torres
-- Description: Complete database schema for online retail platform
-- ================================================

USE master;
GO

-- Drop database if exists
IF EXISTS (SELECT name FROM sys.databases WHERE name = 'ECommerceDB')
BEGIN
    ALTER DATABASE ECommerceDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE ECommerceDB;
END
GO

-- Create database
CREATE DATABASE ECommerceDB;
GO

USE ECommerceDB;
GO

-- ================================================
-- Table: Categories
-- Description: Product categories with hierarchical structure
-- ================================================
CREATE TABLE Categories (
    CategoryID INT IDENTITY(1,1) PRIMARY KEY,
    CategoryName NVARCHAR(100) NOT NULL,
    Description NVARCHAR(500),
    ParentCategoryID INT NULL,
    CreatedDate DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Categories_Parent FOREIGN KEY (ParentCategoryID) 
        REFERENCES Categories(CategoryID)
);
GO

-- ================================================
-- Table: Suppliers
-- Description: Product suppliers information
-- ================================================
CREATE TABLE Suppliers (
    SupplierID INT IDENTITY(1,1) PRIMARY KEY,
    SupplierName NVARCHAR(200) NOT NULL,
    ContactName NVARCHAR(100),
    Email NVARCHAR(100),
    Phone NVARCHAR(20),
    Address NVARCHAR(200),
    City NVARCHAR(100),
    State NVARCHAR(50),
    ZipCode NVARCHAR(20),
    Country NVARCHAR(50) DEFAULT 'USA',
    CreatedDate DATETIME DEFAULT GETDATE()
);
GO

-- ================================================
-- Table: Products
-- Description: Product catalog
-- ================================================
CREATE TABLE Products (
    ProductID INT IDENTITY(1,1) PRIMARY KEY,
    ProductName NVARCHAR(200) NOT NULL,
    CategoryID INT NOT NULL,
    SupplierID INT,
    SKU NVARCHAR(50) UNIQUE NOT NULL,
    Price DECIMAL(10,2) NOT NULL CHECK (Price >= 0),
    Description NVARCHAR(MAX),
    ImageURL NVARCHAR(500),
    IsActive BIT DEFAULT 1,
    DateAdded DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Products_Category FOREIGN KEY (CategoryID) 
        REFERENCES Categories(CategoryID),
    CONSTRAINT FK_Products_Supplier FOREIGN KEY (SupplierID) 
        REFERENCES Suppliers(SupplierID)
);
GO

-- ================================================
-- Table: Inventory
-- Description: Product inventory tracking
-- ================================================
CREATE TABLE Inventory (
    InventoryID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL UNIQUE,
    QuantityInStock INT NOT NULL DEFAULT 0 CHECK (QuantityInStock >= 0),
    ReorderLevel INT NOT NULL DEFAULT 10,
    LastRestocked DATETIME,
    CONSTRAINT FK_Inventory_Product FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID)
);
GO

-- ================================================
-- Table: Customers
-- Description: Customer account information
-- ================================================
CREATE TABLE Customers (
    CustomerID INT IDENTITY(1,1) PRIMARY KEY,
    FirstName NVARCHAR(50) NOT NULL,
    LastName NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100) UNIQUE NOT NULL,
    Phone NVARCHAR(20),
    PasswordHash NVARCHAR(255) NOT NULL,
    DateRegistered DATETIME DEFAULT GETDATE(),
    IsActive BIT DEFAULT 1
);
GO

-- ================================================
-- Table: Addresses
-- Description: Customer shipping and billing addresses
-- ================================================
CREATE TABLE Addresses (
    AddressID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    AddressType NVARCHAR(20) NOT NULL CHECK (AddressType IN ('Shipping', 'Billing')),
    Street NVARCHAR(200) NOT NULL,
    City NVARCHAR(100) NOT NULL,
    State NVARCHAR(50) NOT NULL,
    ZipCode NVARCHAR(20) NOT NULL,
    Country NVARCHAR(50) DEFAULT 'USA',
    IsDefault BIT DEFAULT 0,
    CONSTRAINT FK_Addresses_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) ON DELETE CASCADE
);
GO

-- ================================================
-- Table: PaymentMethods
-- Description: Customer payment information
-- ================================================
CREATE TABLE PaymentMethods (
    PaymentMethodID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    CardType NVARCHAR(20) NOT NULL CHECK (CardType IN ('Visa', 'MasterCard', 'Amex', 'Discover')),
    CardLastFour NVARCHAR(4) NOT NULL,
    CardHolderName NVARCHAR(100) NOT NULL,
    ExpiryMonth INT NOT NULL CHECK (ExpiryMonth BETWEEN 1 AND 12),
    ExpiryYear INT NOT NULL,
    IsDefault BIT DEFAULT 0,
    DateAdded DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_PaymentMethods_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) ON DELETE CASCADE
);
GO

-- ================================================
-- Table: Orders
-- Description: Order header information
-- ================================================
CREATE TABLE Orders (
    OrderID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    OrderDate DATETIME DEFAULT GETDATE(),
    ShippingAddressID INT NOT NULL,
    Status NVARCHAR(20) DEFAULT 'Pending' CHECK (Status IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')),
    SubTotal DECIMAL(10,2) NOT NULL DEFAULT 0,
    TaxAmount DECIMAL(10,2) NOT NULL DEFAULT 0,
    ShippingCost DECIMAL(10,2) NOT NULL DEFAULT 0,
    TotalAmount DECIMAL(10,2) NOT NULL DEFAULT 0,
    PaymentMethodID INT,
    ShippedDate DATETIME NULL,
    DeliveredDate DATETIME NULL,
    CONSTRAINT FK_Orders_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID),
    CONSTRAINT FK_Orders_ShippingAddress FOREIGN KEY (ShippingAddressID) 
        REFERENCES Addresses(AddressID),
    CONSTRAINT FK_Orders_PaymentMethod FOREIGN KEY (PaymentMethodID) 
        REFERENCES PaymentMethods(PaymentMethodID)
);
GO

-- ================================================
-- Table: OrderDetails
-- Description: Individual items in orders
-- ================================================
CREATE TABLE OrderDetails (
    OrderDetailID INT IDENTITY(1,1) PRIMARY KEY,
    OrderID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL CHECK (Quantity > 0),
    UnitPrice DECIMAL(10,2) NOT NULL,
    Subtotal AS (Quantity * UnitPrice) PERSISTED,
    CONSTRAINT FK_OrderDetails_Order FOREIGN KEY (OrderID) 
        REFERENCES Orders(OrderID) ON DELETE CASCADE,
    CONSTRAINT FK_OrderDetails_Product FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID)
);
GO

-- ================================================
-- Table: ShoppingCart
-- Description: Active shopping cart items
-- ================================================
CREATE TABLE ShoppingCart (
    CartID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    Quantity INT NOT NULL DEFAULT 1 CHECK (Quantity > 0),
    DateAdded DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_ShoppingCart_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_ShoppingCart_Product FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID),
    CONSTRAINT UQ_Cart_Customer_Product UNIQUE (CustomerID, ProductID)
);
GO

-- ================================================
-- Table: Wishlist
-- Description: Customer wishlist items
-- ================================================
CREATE TABLE Wishlist (
    WishlistID INT IDENTITY(1,1) PRIMARY KEY,
    CustomerID INT NOT NULL,
    ProductID INT NOT NULL,
    DateAdded DATETIME DEFAULT GETDATE(),
    CONSTRAINT FK_Wishlist_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID) ON DELETE CASCADE,
    CONSTRAINT FK_Wishlist_Product FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID),
    CONSTRAINT UQ_Wishlist_Customer_Product UNIQUE (CustomerID, ProductID)
);
GO

-- ================================================
-- Table: Reviews
-- Description: Product reviews and ratings
-- ================================================
CREATE TABLE Reviews (
    ReviewID INT IDENTITY(1,1) PRIMARY KEY,
    ProductID INT NOT NULL,
    CustomerID INT NOT NULL,
    Rating INT NOT NULL CHECK (Rating BETWEEN 1 AND 5),
    ReviewTitle NVARCHAR(200),
    ReviewText NVARCHAR(MAX),
    ReviewDate DATETIME DEFAULT GETDATE(),
    IsVerifiedPurchase BIT DEFAULT 0,
    HelpfulCount INT DEFAULT 0,
    CONSTRAINT FK_Reviews_Product FOREIGN KEY (ProductID) 
        REFERENCES Products(ProductID),
    CONSTRAINT FK_Reviews_Customer FOREIGN KEY (CustomerID) 
        REFERENCES Customers(CustomerID),
    CONSTRAINT UQ_Review_Product_Customer UNIQUE (ProductID, CustomerID)
);
GO

-- ================================================
-- Create Indexes for Performance
-- ================================================

-- Indexes on Foreign Keys
CREATE INDEX IX_Products_CategoryID ON Products(CategoryID);
CREATE INDEX IX_Products_SupplierID ON Products(SupplierID);
CREATE INDEX IX_Orders_CustomerID ON Orders(CustomerID);
CREATE INDEX IX_Orders_OrderDate ON Orders(OrderDate);
CREATE INDEX IX_OrderDetails_OrderID ON OrderDetails(OrderID);
CREATE INDEX IX_OrderDetails_ProductID ON OrderDetails(ProductID);
CREATE INDEX IX_Reviews_ProductID ON Reviews(ProductID);
CREATE INDEX IX_Reviews_CustomerID ON Reviews(CustomerID);
CREATE INDEX IX_ShoppingCart_CustomerID ON ShoppingCart(CustomerID);
CREATE INDEX IX_Addresses_CustomerID ON Addresses(CustomerID);

-- Composite Indexes for Common Queries
CREATE INDEX IX_Orders_Status_Date ON Orders(Status, OrderDate);
CREATE INDEX IX_Products_Category_Price ON Products(CategoryID, Price);
CREATE INDEX IX_Products_Active_Category ON Products(IsActive, CategoryID);

-- Index for Email Lookups
CREATE INDEX IX_Customers_Email ON Customers(Email);

PRINT 'Database schema created successfully!';
GO
