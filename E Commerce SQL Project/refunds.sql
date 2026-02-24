select * from refunds

--------------------------------------------
-- 2) REFUNDS TABLE
--------------------------------------------
IF OBJECT_ID('dbo.refunds', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.refunds (
        refund_id INT IDENTITY(1,1) PRIMARY KEY,
        return_id INT NOT NULL,

        refund_amount DECIMAL(10,2) NOT NULL CHECK (refund_amount >= 0),
        refund_method VARCHAR(50) NOT NULL DEFAULT 'original_payment',
            -- original_payment, UPI, bank_transfer, wallet, card

        refund_status VARCHAR(50) NOT NULL DEFAULT 'pending',
            -- pending, processing, completed, failed

        issued_at DATETIME2 NULL,

        CONSTRAINT fk_refunds_return
            FOREIGN KEY (return_id) REFERENCES dbo.returns(return_id)
    );
END
GO



----------------------------------------------------
-- INSERT 580 REFUNDS
----------------------------------------------------
;WITH nums AS (
    SELECT TOP (580)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.objects a CROSS JOIN sys.objects b
)
INSERT INTO dbo.refunds 
(return_id, refund_amount, refund_method, refund_status, issued_at)
SELECT
    ABS(CHECKSUM(NEWID())) % 777 + 1 AS return_id,  -- valid link

    (ABS(CHECKSUM(NEWID())) % 2500) + 150 AS refund_amount, -- ₹150–₹2650 approx

    CHOOSE(ABS(CHECKSUM(NEWID())) % 5 + 1,
        'original_payment',
        'UPI',
        'bank_transfer',
        'wallet',
        'card'
    ) AS refund_method,

    CHOOSE(ABS(CHECKSUM(NEWID())) % 4 + 1,
        'pending',
        'processing',
        'completed',
        'failed'
    ) AS refund_status,

    CASE WHEN ABS(CHECKSUM(NEWID())) % 5 = 0 THEN NULL
         ELSE DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 720, '2024-01-01')
    END AS issued_at
FROM nums;
GO 
