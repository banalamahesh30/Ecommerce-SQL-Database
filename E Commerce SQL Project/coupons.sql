------------------------------------------------------------
-- 1) CREATE COUPONS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.coupons', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.coupons (
        id INT IDENTITY(1,1) PRIMARY KEY,
        code VARCHAR(50) NOT NULL UNIQUE,
        discount_type VARCHAR(20) CHECK (discount_type IN ('PERCENT', 'FIXED')),
        discount_value DECIMAL(10,2) NOT NULL,
        min_order_amount DECIMAL(10,2) DEFAULT 0,
        max_usage_per_user INT DEFAULT 1,
        start_date DATETIME NOT NULL,
        end_date DATETIME NOT NULL,
        is_active BIT DEFAULT 1
    );
END
GO


------------------------------------------------------------
-- 2) CREATE ORDER_COUPONS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.order_coupons', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.order_coupons (
        id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL,
        coupon_id INT NOT NULL,
        discount_applied DECIMAL(10,2) NOT NULL,
        FOREIGN KEY (order_id) REFERENCES dbo.orders(id),
        FOREIGN KEY (coupon_id) REFERENCES dbo.coupons(id)
    );
END
GO


------------------------------------------------------------
-- 3) GENERATE 20 RANDOM COUPONS
------------------------------------------------------------
INSERT INTO dbo.coupons (code, discount_type, discount_value, min_order_amount, 
                         max_usage_per_user, start_date, end_date, is_active)
SELECT TOP (20)
    'COUPON' + RIGHT(ABS(CHECKSUM(NEWID())), 6),
    (SELECT TOP 1 v FROM (VALUES ('PERCENT'), ('FIXED')) AS t(v) ORDER BY NEWID()),
    CASE 
        WHEN (SELECT TOP 1 v FROM (VALUES (1),(2),(3)) AS x(v) ORDER BY NEWID()) = 1
            THEN ROUND((ABS(CHECKSUM(NEWID())) % 30) + 5, 2)            -- 5–35% percent
        ELSE ROUND((ABS(CHECKSUM(NEWID())) % 200) + 50, 2)            -- $50–$250 fixed
    END,
    ROUND((ABS(CHECKSUM(NEWID())) % 500) + 100, 2),                    -- min order $100–$600
    (ABS(CHECKSUM(NEWID())) % 3) + 1,                                  -- usage per user 1–3
    DATEADD(DAY, -ABS(CHECKSUM(NEWID())) % 10, GETDATE()),             -- 0–10 days old
    DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 60, GETDATE()),              -- expires in 0–60 days
    1
FROM sys.objects ORDER BY NEWID();
GO



------------------------------------------------------------
-- 4) APPLY COUPONS RANDOMLY TO ORDERS
------------------------------------------------------------
DECLARE @order_id INT, @order_total DECIMAL(10,2);

DECLARE order_cursor CURSOR FOR
    SELECT id,
           (SELECT SUM(line_total) FROM dbo.order_items oi WHERE oi.order_id = o.id)
    FROM dbo.orders o;

OPEN order_cursor;
FETCH NEXT FROM order_cursor INTO @order_id, @order_total;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- 30% chance an order uses a coupon
    IF (ABS(CHECKSUM(NEWID())) % 100) < 30
    BEGIN
        DECLARE @coupon_id INT;

        SELECT TOP 1 @coupon_id = id
        FROM dbo.coupons
        WHERE is_active = 1
          AND start_date <= GETDATE()
          AND end_date >= GETDATE()
          AND min_order_amount <= @order_total
        ORDER BY NEWID();

        IF @coupon_id IS NOT NULL
        BEGIN
            DECLARE @type VARCHAR(20), @value DECIMAL(10,2);
            SELECT @type = discount_type, @value = discount_value
            FROM dbo.coupons WHERE id = @coupon_id;

            DECLARE @discount DECIMAL(10,2);

            IF @type = 'PERCENT'
                SET @discount = @order_total * (@value / 100.0);
            ELSE
                SET @discount = @value;

            SET @discount = IIF(@discount > @order_total, @order_total, @discount);

            INSERT INTO dbo.order_coupons (order_id, coupon_id, discount_applied)
            VALUES (@order_id, @coupon_id, @discount);
        END
    END

    FETCH NEXT FROM order_cursor INTO @order_id, @order_total;
END

CLOSE order_cursor;
DEALLOCATE order_cursor;
GO



------------------------------------------------------------
-- 5) CHECK RESULTS
------------------------------------------------------------
SELECT * FROM dbo.coupons;
SELECT COUNT(*) AS total_orders_with_coupons FROM dbo.order_coupons;
GO

