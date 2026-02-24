
select * from products

------------------------------------------------------------
-- 1) CREATE PRODUCTS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.products', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.products (
        id INT IDENTITY(1,1) PRIMARY KEY,
        category_id INT NOT NULL,
        name VARCHAR(255) NOT NULL,
        brand VARCHAR(100),
        sku VARCHAR(50) UNIQUE,
        description VARCHAR(MAX),
        price DECIMAL(10,2) NOT NULL,
        created_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (category_id) REFERENCES dbo.categories(id)
    );
END
GO


------------------------------------------------------------
-- 2) BRAND LIST
------------------------------------------------------------
DECLARE @Brands TABLE (brand VARCHAR(100));
INSERT INTO @Brands VALUES
 ('Samsung'), ('Apple'), ('Sony'), ('LG'), ('Dell'), ('HP'),
 ('Lenovo'), ('Nike'), ('Adidas'), ('Puma'), ('Boat'),
 ('Realme'), ('Xiaomi'), ('Asus'), ('Philips'),
 ('Panasonic'), ('Zara'), ('H&M'), ('Reebok'),
 ('Fossil'), ('Tupperware'), ('Usha'), ('Prestige');


------------------------------------------------------------
-- 3) PRODUCT NAME PREFIXES
------------------------------------------------------------
DECLARE @Prefixes TABLE (p VARCHAR(255));
INSERT INTO @Prefixes VALUES
 ('Premium'), ('Smart'), ('Advanced'), ('Ultra'), ('Pro'),
 ('Eco'), ('Classic'), ('Modern'), ('Portable'),
 ('Wireless'), ('Digital'), ('Lightweight'),
 ('Dynamic'), ('High-Quality'), ('Super');


------------------------------------------------------------
-- 4) Generate 500 Products
------------------------------------------------------------
DECLARE @i INT = 1;

WHILE @i <= 500
BEGIN
    DECLARE @category INT =
        (SELECT TOP 1 id FROM dbo.categories ORDER BY NEWID());

    DECLARE @prefix VARCHAR(255) =
        (SELECT TOP 1 p FROM @Prefixes ORDER BY NEWID());

    DECLARE @brand VARCHAR(100) =
        (SELECT TOP 1 brand FROM @Brands ORDER BY NEWID());

    DECLARE @baseName VARCHAR(255) =
        CASE 
            WHEN @category = 1 THEN 'Electronic Device'
            WHEN @category = 2 THEN 'Fashion Wear'
            WHEN @category = 3 THEN 'Home Item'
            WHEN @category = 4 THEN 'Beauty Product'
            WHEN @category = 5 THEN 'Sport Item'
            WHEN @category = 6 THEN 'Automotive Gear'
            WHEN @category = 7 THEN 'Book'
            WHEN @category = 8 THEN 'Toy'
            WHEN @category = 9 THEN 'Grocery Item'
            WHEN @category = 10 THEN 'Health Product'
            ELSE 'General Product'
        END;

    DECLARE @name VARCHAR(255) =
        @prefix + ' ' + @baseName + ' ' + CAST(@i AS VARCHAR(10));

    DECLARE @sku VARCHAR(50) =
        'SKU' + RIGHT('00000' + CAST(@i AS VARCHAR(5)), 5);

    DECLARE @price DECIMAL(10,2) =
        (ABS(CHECKSUM(NEWID())) % 5000) + 99;  -- 99 to 5099

    INSERT INTO dbo.products (category_id, name, brand, sku, description, price)
    VALUES
    (
        @category,
        @name,
        @brand,
        @sku,
        'Auto-generated product description for ' + @name,
        @price
    );

    SET @i = @i + 1;
END
GO


------------------------------------------------------------
-- 5) CHECK TOTAL PRODUCTS
------------------------------------------------------------
SELECT * FROM dbo.products;
GO
