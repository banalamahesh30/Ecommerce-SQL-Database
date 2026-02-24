
select * from orders

------------------------------------------------------------
-- 1) CREATE ORDERS TABLE (ADVANCED)
------------------------------------------------------------
IF OBJECT_ID('dbo.orders', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.orders (
        id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        order_status VARCHAR(50) NOT NULL,
        payment_status VARCHAR(50) NOT NULL,
        total_amount DECIMAL(10,2) NOT NULL,
        created_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        updated_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (user_id) REFERENCES dbo.users(id)
    );
END
GO


------------------------------------------------------------
-- 2) ORDER STATUS LIST
------------------------------------------------------------
DECLARE @OrderStatus TABLE (s VARCHAR(50));
INSERT INTO @OrderStatus VALUES
 ('Pending'), ('Confirmed'), ('Shipped'), ('Delivered'), ('Cancelled');


DECLARE @PayStatus TABLE (p VARCHAR(50));
INSERT INTO @PayStatus VALUES
 ('Pending'), ('Paid'), ('Failed'), ('Refunded');


------------------------------------------------------------
-- 3) GENERATE 10,000 ORDERS
------------------------------------------------------------
DECLARE @i INT = 1;

WHILE @i <= 10000
BEGIN
    DECLARE @user INT = 
        (SELECT TOP 1 id FROM dbo.users ORDER BY NEWID());

    DECLARE @order_status VARCHAR(50) = 
        (SELECT TOP 1 s FROM @OrderStatus ORDER BY NEWID());

    DECLARE @payment_status VARCHAR(50) =
        (SELECT TOP 1 p FROM @PayStatus ORDER BY NEWID());

    DECLARE @amount DECIMAL(10,2) =
        (ABS(CHECKSUM(NEWID())) % 5000) + 199;  -- 199 to 5199

    INSERT INTO dbo.orders (user_id, order_status, payment_status, total_amount)
    VALUES (@user, @order_status, @payment_status, @amount);

    SET @i = @i + 1;
END
GO


------------------------------------------------------------
-- 4) CHECK TOTAL ORDERS
------------------------------------------------------------
SELECT * FROM dbo.orders;
GO
