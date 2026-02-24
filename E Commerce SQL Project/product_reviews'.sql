
select * from product_reviews



------------------------------------------------------------
-- 1) CREATE PRODUCT_REVIEWS TABLE
------------------------------------------------------------
IF OBJECT_ID('dbo.product_reviews', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.product_reviews (
        id INT IDENTITY(1,1) PRIMARY KEY,
        user_id INT NOT NULL,
        product_id INT NOT NULL,
        order_id INT NOT NULL,
        rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
        review_text VARCHAR(1000),
        review_date DATETIME DEFAULT GETDATE(),
        FOREIGN KEY (user_id) REFERENCES dbo.users(id),
        FOREIGN KEY (product_id) REFERENCES dbo.products(id),
        FOREIGN KEY (order_id) REFERENCES dbo.orders(id)
    );
END
GO



------------------------------------------------------------
-- 2) GENERATE REVIEWS FOR DELIVERED ORDERS
------------------------------------------------------------
;WITH DeliveredOrders AS (
    SELECT 
        o.id AS order_id,
        o.user_id,
        oi.product_id,
        s.delivered_date
    FROM dbo.shipments s
    INNER JOIN dbo.orders o ON o.id = s.order_id
    INNER JOIN dbo.order_items oi ON o.id = oi.order_id
    WHERE s.delivered_date IS NOT NULL
)
INSERT INTO dbo.product_reviews (user_id, product_id, order_id, rating, review_text, review_date)
SELECT TOP (3000)      -- You can change number of generated reviews
    user_id,
    product_id,
    order_id,
    -- Weighted rating: more 4 and 5 stars
    (SELECT TOP 1 v FROM (VALUES
        (5),(5),(5),
        (4),(4),(4),
        (3),
        (2),
        (1)
    ) AS r(v) ORDER BY NEWID()),
    -- Short realistic review text
    (SELECT TOP 1 v FROM (VALUES
        ('Great product!'),
        ('Very good quality'),
        ('Fast delivery, satisfied'),
        ('Exactly as described'),
        ('Value for money'),
        ('Not as expected'),
        ('Could be better'),
        ('Excellent! Loved it'),
        ('Product is okay'),
        ('High quality and fast shipping')
    ) AS t(v) ORDER BY NEWID()),
    -- Review date: 0–5 days after delivery
    DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 6, delivered_date)
FROM DeliveredOrders
ORDER BY NEWID();
GO


------------------------------------------------------------
-- 3) CHECK TOTAL REVIEWS
------------------------------------------------------------
SELECT * FROM dbo.product_reviews;
GO
