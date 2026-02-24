
select * from categories

------------------------------------------------------------
-- CATEGORIES TABLE + PARENT & SUB-CATEGORIES (ALL IN ONE)
------------------------------------------------------------

-- 1) Create table
IF OBJECT_ID('dbo.categories', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.categories (
        id INT IDENTITY(1,1) PRIMARY KEY,
        name VARCHAR(255) NOT NULL,
        parent_id INT NULL,
        created_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (parent_id) REFERENCES dbo.categories(id)
    );
END
GO


------------------------------------------------------------
-- 2) Insert PARENT categories (10)
------------------------------------------------------------
INSERT INTO dbo.categories (name)
VALUES 
 ('Electronics'),
 ('Fashion'),
 ('Home & Kitchen'),
 ('Beauty & Personal Care'),
 ('Sports & Outdoors'),
 ('Automotive'),
 ('Books'),
 ('Toys & Games'),
 ('Grocery'),
 ('Health & Wellness');
GO


------------------------------------------------------------
-- 3) Insert SUB-Categories (20)
------------------------------------------------------------
INSERT INTO dbo.categories (name, parent_id)
VALUES
 -- Electronics
 ('Mobiles', 1),
 ('Laptops', 1),
 ('Headphones', 1),

 -- Fashion
 ('Men Clothing', 2),
 ('Women Clothing', 2),

 -- Home & Kitchen
 ('Furniture', 3),
 ('Kitchen Tools', 3),

 -- Beauty
 ('Makeup', 4),
 ('Skincare', 4),

 -- Sports
 ('Fitness Equipment', 5),
 ('Sportswear', 5),

 -- Automotive
 ('Car Accessories', 6),
 ('Bike Accessories', 6),

 -- Books
 ('Fiction', 7),
 ('Non-Fiction', 7),

 -- Toys & Games
 ('Educational Toys', 8),
 ('Board Games', 8),

 -- Grocery
 ('Snacks', 9),
 ('Beverages', 9);
GO


------------------------------------------------------------
-- 4) Check result
------------------------------------------------------------
SELECT * FROM dbo.categories ORDER BY parent_id, id;
GO
