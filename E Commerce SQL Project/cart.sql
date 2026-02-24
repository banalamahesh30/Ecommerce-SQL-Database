
select * from cart;

------------------------------------------------------------
-- 1) CREATE CART TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.cart', 'U') IS NULL
BEGIN
  CREATE TABLE dbo.cart (
        id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL UNIQUE,   -- each user has only one cart
        created_at DATETIME2 DEFAULT SYSUTCDATETIME(),
        FOREIGN KEY (user_id) REFERENCES dbo.users(id)
    );
END
GO


------------------------------------------------------------
-- 2) GENERATE CARTS FOR ALL USERS
------------------------------------------------------------
INSERT INTO dbo.cart (user_id)
SELECT id
FROM dbo.users;
GO


------------------------------------------------------------
-- 3) CHECK RESULT
------------------------------------------------------------
SELECT * FROM dbo.cart;
GO
