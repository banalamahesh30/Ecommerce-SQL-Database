select * from payments

------------------------------------------------------------
-- 1) CREATE PAYMENTS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.payments', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.payments (
        id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL,
        amount DECIMAL(10,2) NOT NULL,
        payment_method VARCHAR(50) NOT NULL,
        payment_status VARCHAR(50) NOT NULL,
        payment_date DATETIME NOT NULL,
        FOREIGN KEY (order_id) REFERENCES dbo.orders(id)
    );
END
GO


------------------------------------------------------------
-- 2) GENERATE PAYMENTS FOR ALL ORDERS
------------------------------------------------------------
DECLARE @order_id INT;
DECLARE @order_total DECIMAL(10,2);
DECLARE @order_date DATETIME2; -- Use DATETIME2 to match the column type

DECLARE order_cursor CURSOR FOR
    SELECT o.id,
           (SELECT SUM(line_total) FROM dbo.order_items oi WHERE oi.order_id = o.id),
           o.created_at  -- 🎯 CORRECTED: Using the actual column name 'created_at'
    FROM dbo.orders o;

OPEN order_cursor;
FETCH NEXT FROM order_cursor INTO @order_id, @order_total, @order_date;

WHILE @@FETCH_STATUS = 0
BEGIN
    DECLARE @method VARCHAR(50) =
        (SELECT TOP 1 v FROM (VALUES
            ('Credit Card'), ('PayPal'), ('Bank Transfer'), ('Cash on Delivery')
        ) AS methods(v) ORDER BY NEWID());

    DECLARE @status VARCHAR(50) =
        (SELECT TOP 1 v FROM (VALUES
            ('Completed'), ('Completed'), ('Completed'),     -- weighted toward success
            ('Pending'),
            ('Failed'),
            ('Refunded')
        ) AS stat(v) ORDER BY NEWID());

    -- Payment date: 0–2 days after order
    DECLARE @pay_date DATETIME2 = DATEADD(HOUR, ABS(CHECKSUM(NEWID())) % 48, @order_date);

    INSERT INTO dbo.payments (order_id, amount, payment_method, payment_status, payment_date)
    VALUES (@order_id, @order_total, @method, @status, @pay_date);

    FETCH NEXT FROM order_cursor INTO @order_id, @order_total, @order_date;
END

CLOSE order_cursor;
DEALLOCATE order_cursor;
GO


------------------------------------------------------------
-- 3) CHECK TOTAL PAYMENTS
------------------------------------------------------------
SELECT * from dbo.payments;
GO
