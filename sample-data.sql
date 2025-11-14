-- ================================================
-- E-Commerce Database - Sample Data
-- Author: Victor Torres
-- Description: Realistic sample data for testing and demonstration
-- ================================================

USE ECommerceDB;
GO

PRINT 'Inserting sample data...';
GO

-- ================================================
-- Insert Categories
-- ================================================
SET IDENTITY_INSERT Categories ON;

INSERT INTO Categories (CategoryID, CategoryName, Description, ParentCategoryID) VALUES
(1, 'Electronics', 'Electronic devices and accessories', NULL),
(2, 'Computers', 'Desktop and laptop computers', 1),
(3, 'Smartphones', 'Mobile phones and accessories', 1),
(4, 'Audio', 'Headphones, speakers, and audio equipment', 1),
(5, 'Clothing', 'Apparel and fashion items', NULL),
(6, 'Men''s Clothing', 'Clothing for men', 5),
(7, 'Women''s Clothing', 'Clothing for women', 5),
(8, 'Home & Garden', 'Home improvement and garden supplies', NULL),
(9, 'Furniture', 'Indoor and outdoor furniture', 8),
(10, 'Kitchen', 'Kitchen appliances and tools', 8);

SET IDENTITY_INSERT Categories OFF;
GO

-- ================================================
-- Insert Suppliers
-- ================================================
INSERT INTO Suppliers (SupplierName, ContactName, Email, Phone, Address, City, State, ZipCode) VALUES
('TechWorld Distributors', 'John Smith', 'john@techworld.com', '555-0101', '123 Tech St', 'San Francisco', 'CA', '94105'),
('Global Electronics Inc', 'Sarah Johnson', 'sarah@globalelec.com', '555-0102', '456 Circuit Ave', 'Austin', 'TX', '78701'),
('Fashion Forward LLC', 'Mike Chen', 'mike@fashionforward.com', '555-0103', '789 Style Blvd', 'New York', 'NY', '10001'),
('Home Essentials Co', 'Lisa Brown', 'lisa@homeessentials.com', '555-0104', '321 Living Way', 'Seattle', 'WA', '98101'),
('Premium Audio Systems', 'David Lee', 'david@premiumaudio.com', '555-0105', '654 Sound St', 'Los Angeles', 'CA', '90001');
GO

-- ================================================
-- Insert Products
-- ================================================
INSERT INTO Products (ProductName, CategoryID, SupplierID, SKU, Price, Description, IsActive) VALUES
-- Electronics - Computers
('Dell XPS 15 Laptop', 2, 1, 'COMP-001', 1499.99, 'High-performance laptop with Intel i7 processor, 16GB RAM, 512GB SSD', 1),
('MacBook Pro 14"', 2, 1, 'COMP-002', 1999.99, 'Apple M2 chip, 16GB unified memory, 512GB SSD storage', 1),
('HP Pavilion Desktop', 2, 1, 'COMP-003', 799.99, 'AMD Ryzen 5, 12GB RAM, 256GB SSD + 1TB HDD', 1),

-- Electronics - Smartphones
('iPhone 14 Pro', 3, 2, 'PHONE-001', 999.99, 'Apple iPhone 14 Pro, 256GB, Space Black', 1),
('Samsung Galaxy S23', 3, 2, 'PHONE-002', 899.99, 'Samsung flagship phone, 128GB storage, 8GB RAM', 1),
('Google Pixel 7', 3, 2, 'PHONE-003', 599.99, 'Google Pixel with advanced camera features, 128GB', 1),

-- Electronics - Audio
('Sony WH-1000XM5 Headphones', 4, 5, 'AUDIO-001', 399.99, 'Premium noise-canceling wireless headphones', 1),
('Bose SoundLink Speaker', 4, 5, 'AUDIO-002', 129.99, 'Portable Bluetooth speaker with excellent sound quality', 1),
('AirPods Pro 2nd Gen', 4, 2, 'AUDIO-003', 249.99, 'Apple wireless earbuds with active noise cancellation', 1),

-- Clothing - Men's
('Men''s Casual Shirt', 6, 3, 'CLOTH-M-001', 49.99, '100% cotton casual button-down shirt', 1),
('Men''s Denim Jeans', 6, 3, 'CLOTH-M-002', 79.99, 'Classic fit denim jeans, various sizes', 1),
('Men''s Leather Jacket', 6, 3, 'CLOTH-M-003', 199.99, 'Genuine leather jacket, premium quality', 1),

-- Clothing - Women's
('Women''s Summer Dress', 7, 3, 'CLOTH-W-001', 59.99, 'Floral print summer dress, lightweight fabric', 1),
('Women''s Yoga Pants', 7, 3, 'CLOTH-W-002', 39.99, 'High-waist yoga pants with pocket', 1),
('Women''s Blazer', 7, 3, 'CLOTH-W-003', 129.99, 'Professional blazer for office wear', 1),

-- Home & Garden - Furniture
('Modern Coffee Table', 9, 4, 'FURN-001', 299.99, 'Contemporary glass coffee table with wooden legs', 1),
('Ergonomic Office Chair', 9, 4, 'FURN-002', 349.99, 'Adjustable office chair with lumbar support', 1),
('Queen Size Bed Frame', 9, 4, 'FURN-003', 599.99, 'Solid wood bed frame with headboard', 1),

-- Home & Garden - Kitchen
('KitchenAid Stand Mixer', 10, 4, 'KITCH-001', 379.99, 'Professional 5-quart stand mixer', 1),
('Ninja Blender Set', 10, 4, 'KITCH-002', 99.99, 'High-speed blender with multiple cups', 1),
('Cuisinart Coffee Maker', 10, 4, 'KITCH-003', 89.99, 'Programmable coffee maker, 12-cup capacity', 1);
GO

-- ================================================
-- Insert Inventory
-- ================================================
INSERT INTO Inventory (ProductID, QuantityInStock, ReorderLevel, LastRestocked) VALUES
(1, 25, 10, DATEADD(DAY, -15, GETDATE())),
(2, 15, 5, DATEADD(DAY, -10, GETDATE())),
(3, 30, 10, DATEADD(DAY, -20, GETDATE())),
(4, 40, 15, DATEADD(DAY, -5, GETDATE())),
(5, 35, 15, DATEADD(DAY, -7, GETDATE())),
(6, 45, 15, DATEADD(DAY, -12, GETDATE())),
(7, 50, 20, DATEADD(DAY, -8, GETDATE())),
(8, 60, 20, DATEADD(DAY, -18, GETDATE())),
(9, 75, 25, DATEADD(DAY, -6, GETDATE())),
(10, 100, 30, DATEADD(DAY, -25, GETDATE())),
(11, 120, 40, DATEADD(DAY, -30, GETDATE())),
(12, 80, 25, DATEADD(DAY, -14, GETDATE())),
(13, 90, 30, DATEADD(DAY, -21, GETDATE())),
(14, 70, 20, DATEADD(DAY, -9, GETDATE())),
(15, 85, 25, DATEADD(DAY, -16, GETDATE())),
(16, 20, 10, DATEADD(DAY, -11, GETDATE())),
(17, 18, 10, DATEADD(DAY, -13, GETDATE())),
(18, 12, 5, DATEADD(DAY, -19, GETDATE())),
(19, 55, 20, DATEADD(DAY, -22, GETDATE())),
(20, 40, 15, DATEADD(DAY, -17, GETDATE()));
GO

-- ================================================
-- Insert Customers
-- ================================================
INSERT INTO Customers (FirstName, LastName, Email, Phone, PasswordHash, DateRegistered) VALUES
('John', 'Doe', 'john.doe@email.com', '555-1001', 'hashed_password_1', DATEADD(MONTH, -6, GETDATE())),
('Jane', 'Smith', 'jane.smith@email.com', '555-1002', 'hashed_password_2', DATEADD(MONTH, -5, GETDATE())),
('Robert', 'Johnson', 'robert.j@email.com', '555-1003', 'hashed_password_3', DATEADD(MONTH, -4, GETDATE())),
('Emily', 'Williams', 'emily.w@email.com', '555-1004', 'hashed_password_4', DATEADD(MONTH, -3, GETDATE())),
('Michael', 'Brown', 'michael.b@email.com', '555-1005', 'hashed_password_5', DATEADD(MONTH, -2, GETDATE())),
('Sarah', 'Davis', 'sarah.d@email.com', '555-1006', 'hashed_password_6', DATEADD(MONTH, -1, GETDATE())),
('David', 'Miller', 'david.m@email.com', '555-1007', 'hashed_password_7', DATEADD(DAY, -45, GETDATE())),
('Jessica', 'Wilson', 'jessica.w@email.com', '555-1008', 'hashed_password_8', DATEADD(DAY, -30, GETDATE())),
('James', 'Moore', 'james.m@email.com', '555-1009', 'hashed_password_9', DATEADD(DAY, -20, GETDATE())),
('Lisa', 'Taylor', 'lisa.t@email.com', '555-1010', 'hashed_password_10', DATEADD(DAY, -10, GETDATE()));
GO

-- ================================================
-- Insert Addresses
-- ================================================
INSERT INTO Addresses (CustomerID, AddressType, Street, City, State, ZipCode, IsDefault) VALUES
(1, 'Shipping', '123 Main St', 'New York', 'NY', '10001', 1),
(1, 'Billing', '123 Main St', 'New York', 'NY', '10001', 1),
(2, 'Shipping', '456 Oak Ave', 'Los Angeles', 'CA', '90001', 1),
(2, 'Billing', '456 Oak Ave', 'Los Angeles', 'CA', '90001', 1),
(3, 'Shipping', '789 Pine Rd', 'Chicago', 'IL', '60601', 1),
(3, 'Billing', '789 Pine Rd', 'Chicago', 'IL', '60601', 1),
(4, 'Shipping', '321 Elm St', 'Houston', 'TX', '77001', 1),
(4, 'Billing', '321 Elm St', 'Houston', 'TX', '77001', 1),
(5, 'Shipping', '654 Maple Dr', 'Phoenix', 'AZ', '85001', 1),
(5, 'Billing', '654 Maple Dr', 'Phoenix', 'AZ', '85001', 1),
(6, 'Shipping', '987 Cedar Ln', 'Philadelphia', 'PA', '19101', 1),
(6, 'Billing', '987 Cedar Ln', 'Philadelphia', 'PA', '19101', 1),
(7, 'Shipping', '147 Birch Way', 'San Antonio', 'TX', '78201', 1),
(8, 'Shipping', '258 Spruce Ct', 'San Diego', 'CA', '92101', 1),
(9, 'Shipping', '369 Willow Pl', 'Dallas', 'TX', '75201', 1),
(10, 'Shipping', '741 Ash Blvd', 'San Jose', 'CA', '95101', 1);
GO

-- ================================================
-- Insert Payment Methods
-- ================================================
INSERT INTO PaymentMethods (CustomerID, CardType, CardLastFour, CardHolderName, ExpiryMonth, ExpiryYear, IsDefault) VALUES
(1, 'Visa', '4532', 'John Doe', 12, 2025, 1),
(2, 'MasterCard', '5412', 'Jane Smith', 10, 2026, 1),
(3, 'Amex', '3782', 'Robert Johnson', 8, 2025, 1),
(4, 'Visa', '4916', 'Emily Williams', 6, 2027, 1),
(5, 'Discover', '6011', 'Michael Brown', 4, 2026, 1),
(6, 'MasterCard', '5500', 'Sarah Davis', 2, 2028, 1),
(7, 'Visa', '4024', 'David Miller', 11, 2025, 1),
(8, 'Visa', '4539', 'Jessica Wilson', 9, 2026, 1);
GO

-- ================================================
-- Insert Orders
-- ================================================
INSERT INTO Orders (CustomerID, OrderDate, ShippingAddressID, Status, SubTotal, TaxAmount, ShippingCost, TotalAmount, PaymentMethodID) VALUES
(1, DATEADD(DAY, -30, GETDATE()), 1, 'Delivered', 1549.98, 124.00, 15.00, 1688.98, 1),
(2, DATEADD(DAY, -25, GETDATE()), 3, 'Delivered', 999.99, 80.00, 0.00, 1079.99, 2),
(3, DATEADD(DAY, -20, GETDATE()), 5, 'Delivered', 529.98, 42.40, 12.00, 584.38, 3),
(4, DATEADD(DAY, -15, GETDATE()), 7, 'Shipped', 379.99, 30.40, 0.00, 410.39, 4),
(5, DATEADD(DAY, -10, GETDATE()), 9, 'Processing', 649.97, 52.00, 10.00, 711.97, 5),
(1, DATEADD(DAY, -8, GETDATE()), 1, 'Delivered', 399.99, 32.00, 0.00, 431.99, 1),
(2, DATEADD(DAY, -5, GETDATE()), 3, 'Shipped', 729.98, 58.40, 15.00, 803.38, 2),
(6, DATEADD(DAY, -3, GETDATE()), 11, 'Processing', 189.98, 15.20, 8.00, 213.18, 6),
(7, DATEADD(DAY, -2, GETDATE()), 13, 'Pending', 899.99, 72.00, 0.00, 971.99, 7),
(8, DATEADD(DAY, -1, GETDATE()), 14, 'Pending', 299.99, 24.00, 12.00, 335.99, 8);
GO

-- ================================================
-- Insert Order Details
-- ================================================
INSERT INTO OrderDetails (OrderID, ProductID, Quantity, UnitPrice) VALUES
-- Order 1
(1, 1, 1, 1499.99),
(1, 8, 1, 129.99),

-- Order 2
(2, 4, 1, 999.99),

-- Order 3
(3, 6, 1, 599.99),
(3, 8, 1, 129.99),

-- Order 4
(4, 19, 1, 379.99),

-- Order 5
(5, 7, 1, 399.99),
(5, 9, 1, 249.99),

-- Order 6
(6, 7, 1, 399.99),

-- Order 7
(7, 5, 1, 899.99),
(7, 14, 1, 59.99),

-- Order 8
(8, 20, 2, 89.99),

-- Order 9
(9, 5, 1, 899.99),

-- Order 10
(10, 16, 1, 299.99);
GO

-- ================================================
-- Insert Shopping Cart Items
-- ================================================
INSERT INTO ShoppingCart (CustomerID, ProductID, Quantity, DateAdded) VALUES
(3, 2, 1, DATEADD(HOUR, -2, GETDATE())),
(4, 17, 1, DATEADD(DAY, -1, GETDATE())),
(5, 10, 2, DATEADD(HOUR, -5, GETDATE())),
(9, 12, 1, DATEADD(HOUR, -3, GETDATE())),
(10, 20, 1, DATEADD(DAY, -2, GETDATE()));
GO

-- ================================================
-- Insert Wishlist Items
-- ================================================
INSERT INTO Wishlist (CustomerID, ProductID, DateAdded) VALUES
(1, 2, DATEADD(DAY, -10, GETDATE())),
(1, 19, DATEADD(DAY, -5, GETDATE())),
(2, 18, DATEADD(DAY, -7, GETDATE())),
(3, 7, DATEADD(DAY, -3, GETDATE())),
(4, 16, DATEADD(DAY, -12, GETDATE())),
(5, 1, DATEADD(DAY, -8, GETDATE()));
GO

-- ================================================
-- Insert Reviews
-- ================================================
INSERT INTO Reviews (ProductID, CustomerID, Rating, ReviewTitle, ReviewText, ReviewDate, IsVerifiedPurchase, HelpfulCount) VALUES
(1, 1, 5, 'Excellent laptop!', 'This laptop exceeded my expectations. Fast, reliable, and great build quality.', DATEADD(DAY, -28, GETDATE()), 1, 5),
(4, 2, 5, 'Best phone ever', 'Amazing camera quality and battery life. Worth every penny!', DATEADD(DAY, -23, GETDATE()), 1, 8),
(6, 3, 4, 'Good value', 'Great phone for the price. A few minor issues but overall satisfied.', DATEADD(DAY, -18, GETDATE()), 1, 3),
(19, 4, 5, 'Kitchen essential', 'This mixer is a game-changer for baking. Highly recommend!', DATEADD(DAY, -13, GETDATE()), 1, 6),
(7, 1, 5, 'Perfect headphones', 'Best noise cancellation I''ve experienced. Sound quality is superb.', DATEADD(DAY, -6, GETDATE()), 1, 4),
(5, 2, 4, 'Solid phone', 'Great performance and features. Only complaint is battery could be better.', DATEADD(DAY, -3, GETDATE()), 1, 2),
(8, 3, 5, 'Love it!', 'Perfect portable speaker. Great sound for its size.', DATEADD(DAY, -17, GETDATE()), 1, 7),
(1, 5, 4, 'Very good', 'Fast and reliable laptop. Display could be brighter.', DATEADD(DAY, -8, GETDATE()), 0, 1);
GO

GO

PRINT 'Sample data inserted successfully!';
PRINT '';
PRINT 'Database Statistics:';

DECLARE @Stats NVARCHAR(MAX);
SELECT @Stats = 
    '- Categories: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Categories;
PRINT @Stats;

SELECT @Stats = 
    '- Suppliers: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Suppliers;
PRINT @Stats;

SELECT @Stats = 
    '- Products: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Products;
PRINT @Stats;

SELECT @Stats = 
    '- Customers: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Customers;
PRINT @Stats;

SELECT @Stats = 
    '- Orders: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Orders;
PRINT @Stats;

SELECT @Stats = 
    '- Order Details: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM OrderDetails;
PRINT @Stats;

SELECT @Stats = 
    '- Reviews: ' + CAST(COUNT(*) AS VARCHAR(10)) FROM Reviews;
PRINT @Stats;
GO
