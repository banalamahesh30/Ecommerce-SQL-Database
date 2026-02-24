------------------------------------------------------------
-- 1) CREATE INVENTORY TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.inventory', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.inventory (
        id INT IDENTITY(1,1) PRIMARY KEY,
        product_id INT NOT NULL,
        quantity INT NOT NULL,
        updated_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (product_id) REFERENCES dbo.products(id)
    );
END
GO


------------------------------------------------------------
-- 2) INSERT STOCK FOR ALL PRODUCTS
------------------------------------------------------------
INSERT INTO dbo.inventory (product_id, quantity)
SELECT 
    id AS product_id,
    (ABS(CHECKSUM(NEWID())) % 300) + 20  -- stock between 20 and 320
FROM dbo.products;
GO


------------------------------------------------------------
-- 3) CHECK INVENTORY COUNT
------------------------------------------------------------
SELECT * FROM dbo.inventory;
GO
