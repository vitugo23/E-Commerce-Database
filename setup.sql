-- ================================================
-- E-Commerce Database - Master Setup Script
-- Author: Victor Torres
-- Description: Complete database setup in one script
-- ================================================

PRINT '================================================';
PRINT 'E-Commerce Database Setup';
PRINT 'Author: Victor Torres';
PRINT '================================================';
PRINT '';

-- Execute Schema Creation
PRINT 'Step 1: Creating database schema...';
:r schema.sql
PRINT 'Schema created successfully!';
PRINT '';

-- Execute Sample Data
PRINT 'Step 2: Inserting sample data...';
:r sample-data.sql
PRINT 'Sample data inserted successfully!';
PRINT '';

-- Execute Stored Procedures
PRINT 'Step 3: Creating stored procedures...';
:r stored-procedures.sql
PRINT 'Stored procedures created successfully!';
PRINT '';

-- Execute Views
PRINT 'Step 4: Creating views...';
:r views.sql
PRINT 'Views created successfully!';
PRINT '';

PRINT '================================================';
PRINT 'Database setup completed successfully!';
PRINT '================================================';
PRINT '';
PRINT 'You can now:';
PRINT '1. Query the views (SELECT * FROM vw_ProductCatalog)';
PRINT '2. Execute stored procedures (EXEC sp_GetProductDetails @ProductID = 1)';
PRINT '3. Run complex queries from complex-queries.sql';
PRINT '';
PRINT 'For testing, try:';
PRINT '  - SELECT * FROM vw_ProductCatalog;';
PRINT '  - EXEC sp_GetCartSummary @CustomerID = 1;';
PRINT '  - SELECT * FROM vw_CustomerOrderStats;';
PRINT '';
