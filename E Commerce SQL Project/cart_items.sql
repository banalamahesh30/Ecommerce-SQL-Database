
select * from cart_items
------------------------------------------------------------
-- 1) CREATE CART_ITEMS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.cart_items', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.cart_items (
        id INT IDENTITY(1,1) PRIMARY KEY,
        cart_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL CHECK (quantity > 0),
        added_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (cart_id) REFERENCES dbo.cart(id),
        FOREIGN KEY (product_id) REFERENCES dbo.products(id)
    );
END
GO


------------------------------------------------------------
-- 2) AUTO-GENERATE RANDOM CART ITEMS
-- Each cart gets 0 to 5 items
------------------------------------------------------------
DECLARE @cart_count INT = (SELECT COUNT(*) FROM dbo.cart);
DECLARE @i INT = 1;

WHILE @i <= @cart_count
BEGIN
    DECLARE @cart_id INT = @i;

    -- Random number of items (0 to 5)
    DECLARE @items INT = ABS(CHECKSUM(NEWID())) % 6;

    DECLARE @j INT = 1;

    WHILE @j <= @items
    BEGIN
        INSERT INTO dbo.cart_items (cart_id, product_id, quantity)
        SELECT 
            @cart_id,
            (SELECT TOP 1 id FROM dbo.products ORDER BY NEWID()) AS random_product,
            (ABS(CHECKSUM(NEWID())) % 3) + 1 AS quantity; -- 1 to 3

        SET @j = @j + 1;
    END

    SET @i = @i + 1;
END
GO


------------------------------------------------------------
-- 3) CHECK HOW MANY CART ITEMS GENERATED
------------------------------------------------------------
SELECT * FROM dbo.cart_items;
GO
