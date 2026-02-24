



select * from returns

IF OBJECT_ID('dbo.returns', 'U') IS NOT NULL DROP TABLE dbo.returns;
GO

CREATE TABLE dbo.returns (
    id INT IDENTITY(1,1) PRIMARY KEY,
    order_id INT NOT NULL,
    order_item_id INT NOT NULL,
    customer_id INT NOT NULL,
    return_reason VARCHAR(100) NOT NULL,
    quality_check VARCHAR(50) NOT NULL CHECK (quality_check IN ('pending', 'passed', 'failed')),
    return_status VARCHAR(50) NOT NULL CHECK (return_status IN ('requested', 'approved', 'rejected', 'received', 'completed')),
    created_at DATE NOT NULL,
    updated_at DATE NULL
);
GO

select * from returns
;WITH DataGen AS (
    SELECT TOP (1500)
        ABS(CHECKSUM(NEWID())) % 7777 + 1 AS customer_id,
        ABS(CHECKSUM(NEWID())) % 20000 + 1 AS order_id,
        ABS(CHECKSUM(NEWID())) % 50000 + 1 AS order_item_id,

        -- Safe return reason
        CASE (ABS(CHECKSUM(NEWID())) % 5)
            WHEN 0 THEN 'Item defective'
            WHEN 1 THEN 'Wrong size'
            WHEN 2 THEN 'Wrong item sent'
            WHEN 3 THEN 'Not satisfied'
            ELSE 'Color mismatch'
        END AS return_reason,

        -- Safe quality check
        CASE (ABS(CHECKSUM(NEWID())) % 3)
            WHEN 0 THEN 'pending'
            WHEN 1 THEN 'passed'
            ELSE 'failed'
        END AS quality_check,

        -- Safe status
        CASE (ABS(CHECKSUM(NEWID())) % 5)
            WHEN 0 THEN 'requested'
            WHEN 1 THEN 'approved'
            WHEN 2 THEN 'rejected'
            WHEN 3 THEN 'received'
            ELSE 'completed'
        END AS return_status,

        -- Safe created date 2024-2025
        DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 700, '2024-01-01') AS created_at
    FROM master..spt_values
)
INSERT INTO returns (order_id, order_item_id, customer_id, return_reason, quality_check, return_status, created_at)
SELECT order_id, order_item_id, customer_id, return_reason, quality_check, return_status, created_at
FROM DataGen;
