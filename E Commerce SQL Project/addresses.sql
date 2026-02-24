
select * from addresses

-------------------------------------------------------------------------------
-- 0) OPTIONAL: Clear existing addresses before generating new (uncomment)
-- TRUNCATE TABLE dbo.addresses;
-------------------------------------------------------------------------------

-------------------------------------------------------------------------------
-- 1) Create addresses table without created_at
-------------------------------------------------------------------------------
IF OBJECT_ID('dbo.addresses','U') IS NULL
BEGIN
CREATE TABLE dbo.addresses (
        id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        address_type VARCHAR(50) NOT NULL DEFAULT 'Unassigned',
        line1 VARCHAR(255) NOT NULL,
        line2 VARCHAR(255),
        city VARCHAR(100),
        state VARCHAR(100),
        postal_code VARCHAR(20),
        country VARCHAR(100) DEFAULT 'India',
        is_default BIT DEFAULT 0,
        FOREIGN KEY (user_id) REFERENCES dbo.users(id)
    );
END
GO

-------------------------------------------------------------------------------
-- 2) CITY / STATE POOL
-------------------------------------------------------------------------------
DECLARE @Cities TABLE (city VARCHAR(100), state_name VARCHAR(100));
INSERT INTO @Cities VALUES
 ('Mumbai','Maharashtra'), ('Delhi','Delhi'), ('Bengaluru','Karnataka'),
 ('Hyderabad','Telangana'), ('Chennai','Tamil Nadu'),
 ('Pune','Maharashtra'), ('Kochi','Kerala'), ('Kolkata','West Bengal'),
 ('Ahmedabad','Gujarat'), ('Jaipur','Rajasthan'),
 ('Indore','Madhya Pradesh'), ('Surat','Gujarat'),
 ('Lucknow','Uttar Pradesh'), ('Bhopal','Madhya Pradesh'),
 ('Mysuru','Karnataka');

-------------------------------------------------------------------------------
-- 3) Generate 1–3 random addresses per user
-------------------------------------------------------------------------------
;WITH Users AS (
    SELECT id AS user_id FROM dbo.users
),
AddrCount AS (
    SELECT 
        user_id,
        ABS(CHECKSUM(NEWID())) % 3 + 1 AS address_count
    FROM Users
),
Expanded AS (
    SELECT 
        ac.user_id,
        ROW_NUMBER() OVER (PARTITION BY ac.user_id ORDER BY (SELECT NULL)) AS seq
    FROM AddrCount ac
    CROSS APPLY (
        SELECT TOP (ac.address_count) 1 AS dummy 
        FROM sys.objects
    ) x
),
FinalList AS (
    SELECT 
        user_id,
        seq,
        ROW_NUMBER() OVER (ORDER BY NEWID()) AS global_row
    FROM Expanded
),
CityShuffle AS (
    SELECT 
        city,
        state_name,
        ROW_NUMBER() OVER (ORDER BY NEWID()) AS rn
    FROM @Cities
),
CityAssigned AS (
    SELECT 
        f.user_id,
        f.seq,
        f.global_row,
        c.city,
        c.state_name
    FROM FinalList f
    JOIN CityShuffle c
        ON (f.global_row % (SELECT COUNT(*) FROM @Cities)) = (c.rn - 1)
)

-------------------------------------------------------------------------------
-- 4) INSERT Final Addresses (no created_at)
-------------------------------------------------------------------------------
INSERT INTO dbo.addresses
(user_id, address_type, line1, line2, city, state, postal_code, is_default)
SELECT 
    user_id,
    'Unassigned',
    'Building ' + CAST(ABS(CHECKSUM(NEWID())) % 900 + 100 AS VARCHAR(10)),
    'Street ' + CAST(ABS(CHECKSUM(NEWID())) % 200 + 1 AS VARCHAR(10)),
    city,
    state_name,
    RIGHT('000000' + CAST(ABS(CHECKSUM(NEWID())) % 999999 AS VARCHAR(6)), 6),
    CASE WHEN seq = 1 THEN 1 ELSE 0 END
FROM CityAssigned;
GO

-------------------------------------------------------------------------------
-- 5) Assign Final Address Types With Exact % Split
-------------------------------------------------------------------------------
;WITH Ordered AS (
    SELECT 
        id,
        ROW_NUMBER() OVER (ORDER BY NEWID()) AS rn,
        COUNT(*) OVER () AS total_cnt
    FROM dbo.addresses
)
UPDATE a
SET address_type =
    CASE
        WHEN rn <= total_cnt * 0.12 THEN 'Shipping'
        WHEN rn <= total_cnt * 0.40 THEN 'Billing'
        WHEN rn <= total_cnt * 0.75 THEN 'Home'
        ELSE 'Office'
    END
FROM dbo.addresses a
JOIN Ordered o ON a.id = o.id;
GO

-------------------------------------------------------------------------------
-- 6) VIEW Results
-------------------------------------------------------------------------------
SELECT 
    address_type,
    COUNT(*) AS total
FROM dbo.addresses
GROUP BY address_type;

SELECT  * FROM dbo.addresses 
