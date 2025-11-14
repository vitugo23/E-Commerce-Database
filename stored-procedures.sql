-- ================================================
-- E-Commerce Database - Stored Procedures
-- Author: Victor Torres
-- Description: Business logic implementation through stored procedures
-- ================================================

USE ECommerceDB;
GO

-- ================================================
-- SP: Add Product to Shopping Cart
-- Description: Adds or updates quantity for a product in cart
-- ================================================
CREATE OR ALTER PROCEDURE sp_AddToCart
    @CustomerID INT,
    @ProductID INT,
    @Quantity INT = 1
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Check if product exists and is active
        IF NOT EXISTS (SELECT 1 FROM Products WHERE ProductID = @ProductID AND IsActive = 1)
        BEGIN
            THROW 50001, 'Product not found or inactive', 1;
        END
        
        -- Check if enough inventory
        DECLARE @AvailableStock INT;
        SELECT @AvailableStock = QuantityInStock 
        FROM Inventory 
        WHERE ProductID = @ProductID;
        
        IF @Quantity > @AvailableStock
        BEGIN
            THROW 50002, 'Insufficient inventory', 1;
        END
        
        -- Add or update cart item
        IF EXISTS (SELECT 1 FROM ShoppingCart WHERE CustomerID = @CustomerID AND ProductID = @ProductID)
        BEGIN
            UPDATE ShoppingCart
            SET Quantity = Quantity + @Quantity,
                DateAdded = GETDATE()
            WHERE CustomerID = @CustomerID AND ProductID = @ProductID;
        END
        ELSE
        BEGIN
            INSERT INTO ShoppingCart (CustomerID, ProductID, Quantity)
            VALUES (@CustomerID, @ProductID, @Quantity);
        END
        
        COMMIT TRANSACTION;
        
        SELECT 'Product added to cart successfully' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        THROW;
    END CATCH
END;
GO

-- ================================================
-- SP: Place Order from Shopping Cart
-- Description: Creates order from current cart items
-- ================================================
CREATE OR ALTER PROCEDURE sp_PlaceOrder
    @CustomerID INT,
    @ShippingAddressID INT,
    @PaymentMethodID INT = NULL,
    @OrderID INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        BEGIN TRANSACTION;
        
        -- Verify customer has items in cart
        IF NOT EXISTS (SELECT 1 FROM ShoppingCart WHERE CustomerID = @CustomerID)
        BEGIN
            THROW 50003, 'Shopping cart is empty', 1;
        END
        
        -- Calculate order totals
        DECLARE @SubTotal DECIMAL(10,2);
        DECLARE @TaxAmount DECIMAL(10,2);
        DECLARE @ShippingCost DECIMAL(10,2);
        DECLARE @TotalAmount DECIMAL(10,2);
        
        SELECT @SubTotal = SUM(p.Price * sc.Quantity)
        FROM ShoppingCart sc
        INNER JOIN Products p ON sc.ProductID = p.ProductID
        WHERE sc.CustomerID = @CustomerID;
        
        SET @TaxAmount = @SubTotal * 0.08; -- 8% tax
        SET @ShippingCost = CASE WHEN @SubTotal >= 50 THEN 0 ELSE 10 END; -- Free shipping over $50
        SET @TotalAmount = @SubTotal + @TaxAmount + @ShippingCost;
        
        -- Create order
        INSERT INTO Orders (CustomerID, ShippingAddressID, PaymentMethodID, Status, SubTotal, TaxAmount, ShippingCost, TotalAmount)
        VALUES (@CustomerID, @ShippingAddressID, @PaymentMethodID, 'Pending', @SubTotal, @TaxAmount, @ShippingCost, @TotalAmount);
        
        SET @OrderID = SCOPE_IDENTITY();
        
        -- Create order details from cart
        INSERT INTO OrderDetails (OrderID, ProductID, Quantity, UnitPrice)
        SELECT @OrderID, sc.ProductID, sc.Quantity, p.Price
        FROM ShoppingCart sc
        INNER JOIN Products p ON sc.ProductID = p.ProductID
        WHERE sc.CustomerID = @CustomerID;
        
        -- Update inventory
        UPDATE i
        SET i.QuantityInStock = i.QuantityInStock - sc.Quantity
        FROM Inventory i
        INNER JOIN ShoppingCart sc ON i.ProductID = sc.ProductID
        WHERE sc.CustomerID = @CustomerID;
        
        -- Clear shopping cart
        DELETE FROM ShoppingCart WHERE CustomerID = @CustomerID;
        
        COMMIT TRANSACTION;
        
        SELECT @OrderID AS OrderID, 'Order placed successfully' AS Message;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        
        THROW;
    END CATCH
END;
GO

-- ================================================
-- SP: Update Order Status
-- Description: Updates order status with validation
-- ================================================
CREATE OR ALTER PROCEDURE sp_UpdateOrderStatus
    @OrderID INT,
    @NewStatus NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate status
        IF @NewStatus NOT IN ('Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled')
        BEGIN
            THROW 50004, 'Invalid order status', 1;
        END
        
        -- Update order
        UPDATE Orders
        SET Status = @NewStatus,
            ShippedDate = CASE WHEN @NewStatus = 'Shipped' THEN GETDATE() ELSE ShippedDate END,
            DeliveredDate = CASE WHEN @NewStatus = 'Delivered' THEN GETDATE() ELSE DeliveredDate END
        WHERE OrderID = @OrderID;
        
        IF @@ROWCOUNT = 0
        BEGIN
            THROW 50005, 'Order not found', 1;
        END
        
        SELECT 'Order status updated successfully' AS Message;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- ================================================
-- SP: Get Product Details
-- Description: Returns comprehensive product information
-- ================================================
CREATE OR ALTER PROCEDURE sp_GetProductDetails
    @ProductID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        p.ProductID,
        p.ProductName,
        p.SKU,
        p.Price,
        p.Description,
        p.ImageURL,
        c.CategoryName,
        s.SupplierName,
        i.QuantityInStock,
        AVG(CAST(r.Rating AS FLOAT)) AS AvgRating,
        COUNT(r.ReviewID) AS TotalReviews
    FROM Products p
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID
    LEFT JOIN Suppliers s ON p.SupplierID = s.SupplierID
    LEFT JOIN Inventory i ON p.ProductID = i.ProductID
    LEFT JOIN Reviews r ON p.ProductID = r.ProductID
    WHERE p.ProductID = @ProductID
    GROUP BY p.ProductID, p.ProductName, p.SKU, p.Price, p.Description, 
             p.ImageURL, c.CategoryName, s.SupplierName, i.QuantityInStock;
END;
GO

-- ================================================
-- SP: Add Product Review
-- Description: Adds customer review for a product
-- ================================================
CREATE OR ALTER PROCEDURE sp_AddProductReview
    @ProductID INT,
    @CustomerID INT,
    @Rating INT,
    @ReviewTitle NVARCHAR(200) = NULL,
    @ReviewText NVARCHAR(MAX) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        -- Validate rating
        IF @Rating NOT BETWEEN 1 AND 5
        BEGIN
            THROW 50006, 'Rating must be between 1 and 5', 1;
        END
        
        -- Check if customer already reviewed this product
        IF EXISTS (SELECT 1 FROM Reviews WHERE ProductID = @ProductID AND CustomerID = @CustomerID)
        BEGIN
            THROW 50007, 'Customer has already reviewed this product', 1;
        END
        
        -- Check if verified purchase
        DECLARE @IsVerifiedPurchase BIT = 0;
        IF EXISTS (
            SELECT 1 
            FROM Orders o
            INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
            WHERE o.CustomerID = @CustomerID 
            AND od.ProductID = @ProductID
            AND o.Status = 'Delivered'
        )
        BEGIN
            SET @IsVerifiedPurchase = 1;
        END
        
        -- Insert review
        INSERT INTO Reviews (ProductID, CustomerID, Rating, ReviewTitle, ReviewText, IsVerifiedPurchase)
        VALUES (@ProductID, @CustomerID, @Rating, @ReviewTitle, @ReviewText, @IsVerifiedPurchase);
        
        SELECT 'Review added successfully' AS Message;
    END TRY
    BEGIN CATCH
        THROW;
    END CATCH
END;
GO

-- ================================================
-- SP: Get Customer Cart Summary
-- Description: Returns cart items with totals
-- ================================================
CREATE OR ALTER PROCEDURE sp_GetCartSummary
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Cart items
    SELECT 
        sc.CartID,
        p.ProductID,
        p.ProductName,
        p.Price,
        sc.Quantity,
        (p.Price * sc.Quantity) AS Subtotal,
        i.QuantityInStock
    FROM ShoppingCart sc
    INNER JOIN Products p ON sc.ProductID = p.ProductID
    INNER JOIN Inventory i ON p.ProductID = i.ProductID
    WHERE sc.CustomerID = @CustomerID;
    
    -- Cart totals
    SELECT 
        SUM(p.Price * sc.Quantity) AS SubTotal,
        SUM(p.Price * sc.Quantity) * 0.08 AS TaxAmount,
        CASE WHEN SUM(p.Price * sc.Quantity) >= 50 THEN 0 ELSE 10 END AS ShippingCost,
        SUM(p.Price * sc.Quantity) * 1.08 + 
        CASE WHEN SUM(p.Price * sc.Quantity) >= 50 THEN 0 ELSE 10 END AS TotalAmount
    FROM ShoppingCart sc
    INNER JOIN Products p ON sc.ProductID = p.ProductID
    WHERE sc.CustomerID = @CustomerID;
END;
GO

-- ================================================
-- SP: Get Low Stock Products
-- Description: Returns products that need reordering
-- ================================================
CREATE OR ALTER PROCEDURE sp_GetLowStockProducts
AS
BEGIN
    SET NOCOUNT ON;
    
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
        s.Phone AS SupplierPhone
    FROM Products p
    INNER JOIN Inventory i ON p.ProductID = i.ProductID
    INNER JOIN Categories c ON p.CategoryID = c.CategoryID
    LEFT JOIN Suppliers s ON p.SupplierID = s.SupplierID
    WHERE i.QuantityInStock <= i.ReorderLevel
    ORDER BY (i.ReorderLevel - i.QuantityInStock) DESC;
END;
GO

-- ================================================
-- SP: Get Customer Order History
-- Description: Returns complete order history for a customer
-- ================================================
CREATE OR ALTER PROCEDURE sp_GetCustomerOrderHistory
    @CustomerID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        o.OrderID,
        o.OrderDate,
        o.Status,
        o.TotalAmount,
        COUNT(od.OrderDetailID) AS TotalItems,
        STRING_AGG(p.ProductName, ', ') AS Products
    FROM Orders o
    INNER JOIN OrderDetails od ON o.OrderID = od.OrderID
    INNER JOIN Products p ON od.ProductID = p.ProductID
    WHERE o.CustomerID = @CustomerID
    GROUP BY o.OrderID, o.OrderDate, o.Status, o.TotalAmount
    ORDER BY o.OrderDate DESC;
END;
GO

PRINT 'Stored procedures created successfully!';
GO
