
select * from dbo.order_items
------------------------------------------------------------
-- 1) CREATE ORDER_ITEMS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.order_items', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.order_items (
        id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL,
        product_id INT NOT NULL,
        quantity INT NOT NULL CHECK (quantity > 0),
        price DECIMAL(10,2) NOT NULL,
        line_total DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (order_id) REFERENCES dbo.orders(id),
        FOREIGN KEY (product_id) REFERENCES dbo.products(id)
    );
END
GO


------------------------------------------------------------
-- 2) AUTO-GENERATE ORDER ITEMS FOR EVERY ORDER
-- Each order gets 1–4 random products
------------------------------------------------------------
DECLARE @order_count INT = (SELECT COUNT(*) FROM dbo.orders);
DECLARE @i INT = 1;

WHILE @i <= @order_count
BEGIN
    DECLARE @order_id INT = @i;

    -- Random number of products per order: 1 to 4
    DECLARE @items INT = (ABS(CHECKSUM(NEWID())) % 4) + 1;

    DECLARE @j INT = 1;

    WHILE @j <= @items
    BEGIN
        DECLARE @product_id INT =
            (SELECT TOP 1 id FROM dbo.products ORDER BY NEWID());

        DECLARE @quantity INT =
            (ABS(CHECKSUM(NEWID())) % 3) + 1;  -- quantity 1–3

        DECLARE @price DECIMAL(10,2) =
            (SELECT price FROM dbo.products WHERE id = @product_id);

        DECLARE @line_total DECIMAL(10,2) = @price * @quantity;

        INSERT INTO dbo.order_items (order_id, product_id, quantity, price, line_total)
        VALUES (@order_id, @product_id, @quantity, @price, @line_total);

        SET @j = @j + 1;
    END

    SET @i = @i + 1;
END
GO


------------------------------------------------------------
-- 3) CHECK TOTAL ORDER ITEMS
------------------------------------------------------------
SELECT * FROM dbo.order_items;
GO
