-- 1) CREATE SHIPMENTS TABLE (if it doesn't exist)
------------------------------------------------------------
IF OBJECT_ID('dbo.shipments', 'U') IS NULL

    CREATE TABLE dbo.shipments (
        id INT IDENTITY(1,1) PRIMARY KEY,
        order_id INT NOT NULL,
        shipping_method VARCHAR(50) NOT NULL,
        tracking_number VARCHAR(100) UNIQUE,
        shipment_status VARCHAR(50) NOT NULL,
        shipped_date DATETIME2 NOT NULL,
        delivered_date DATETIME2 NULL,
        FOREIGN KEY (order_id) REFERENCES dbo.orders(id)
    );

------------------------------------------------------------
-- 2) AUTO-GENERATE SHIPMENTS FOR ALL ORDERS
------------------------------------------------------------

-- 🛑 SAFETY CHECK: Close and deallocate the cursor if it exists from a failed run.
IF CURSOR_STATUS('local', 'order_cursor') >= 0
BEGIN
    CLOSE order_cursor;
    DEALLOCATE order_cursor;
END
GO

-- 🛑 Declare variables for the cursor fetch
DECLARE @order_id INT;
DECLARE @order_date DATETIME2;

-- Statuses for simulation
DECLARE @ShippingMethod TABLE (m VARCHAR(50));
INSERT INTO @ShippingMethod VALUES 
 ('Standard'), ('Express'), ('Overnight');

DECLARE @ShipmentStatus TABLE (s VARCHAR(50));
INSERT INTO @ShipmentStatus VALUES
 ('Processing'), ('Awaiting Pickup'), ('In Transit'), ('Delivered'), ('Exception');

-- 🛑 Cursor Definition
DECLARE order_cursor CURSOR LOCAL FOR
    SELECT o.id, o.created_at
    FROM dbo.orders o
    WHERE NOT EXISTS (SELECT 1 FROM dbo.shipments s WHERE s.order_id = o.id);

OPEN order_cursor;
FETCH NEXT FROM order_cursor INTO @order_id, @order_date;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Simulate shipping method, status, and dates
    DECLARE @method VARCHAR(50) = 
        (SELECT TOP 1 m FROM @ShippingMethod ORDER BY NEWID());

    DECLARE @status VARCHAR(50) = 
        (SELECT TOP 1 s FROM @ShipmentStatus ORDER BY NEWID());
    
    -- Shipped date: 1-3 days after order creation
    DECLARE @shipped_date DATETIME2 = DATEADD(HOUR, 
        (ABS(CHECKSUM(NEWID())) % 48) + 24, @order_date); -- 24 to 72 hours

    -- Delivered date (if status is Delivered)
    DECLARE @delivered_date DATETIME2 = NULL;
    IF @status = 'Delivered'
    BEGIN
        -- Delivered date: 3-7 days after the shipped date (72 to 168 hours)
        SET @delivered_date = DATEADD(HOUR, 
            (ABS(CHECKSUM(NEWID())) % 96) + 72, @shipped_date);
    END
    
    -- 🛑 INSERT the new shipment record
    INSERT INTO dbo.shipments (
        order_id,
        shipping_method,
        tracking_number,
        shipment_status,
        shipped_date,
        delivered_date
    )
    VALUES (
        @order_id,
        @method,
        CONVERT(VARCHAR(36), NEWID()), -- Generate a unique tracking number
        @status,
        @shipped_date,
        @delivered_date
    );

    FETCH NEXT FROM order_cursor INTO @order_id, @order_date;
END
-- 🛑 CLEANUP: Close and deallocate the cursor
CLOSE order_cursor;
DEALLOCATE order_cursor;
GO

select * from shipments