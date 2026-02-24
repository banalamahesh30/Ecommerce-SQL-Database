
select * from users


IF OBJECT_ID('dbo.users','U') IS NOT NULL
    DROP TABLE dbo.users;
GO

CREATE TABLE dbo.users (
    id INT IDENTITY(1,1) PRIMARY KEY,
    full_name VARCHAR(255),
    email VARCHAR(255) UNIQUE NOT NULL,
    phone VARCHAR(20),
    role VARCHAR(30) NOT NULL DEFAULT 'customer',
    is_active BIT NOT NULL DEFAULT 1,
    created_at DATE NOT NULL
);
GO

DECLARE @FirstNames TABLE (fn VARCHAR(100));
DECLARE @LastNames TABLE (ln VARCHAR(100));

INSERT INTO @FirstNames VALUES
('Aarav'),('Avni'),('Rohan'),('Kavya'),('Aditya'),
('Sneha'),('Rahul'),('Ananya'),('Vijay'),('Meera'),
('Karthik'),('Aisha'),('Nikhil'),('Divya'),('Ishita'),
('Manish'),('Varun'),('Simran'),('Harsha'),('Suresh'),
('Ritika'),('Neha'),('Tarun'),('Riya'),('Mohit'),
('Vidya'),('Kiran'),('Lakshmi'),('Arjun'),('Tanya'),
('Sahil'),('Shruti'),('Pooja'),('Priya'),('Zara'),
('Faiz'),('Reena'),('Vivek'),('Sana'),('Imran');

INSERT INTO @LastNames VALUES
('Sharma'),('Menon'),('Kumar'),('Reddy'),('Verma'),
('Nair'),('Singh'),('Rao'),('Das'),('Iyer'),
('Joshi'),('Khan'),('Patel'),('Gupta'),('Agarwal'),
('Chowdhury'),('Bose'),('Shetty'),('Yadav'),('Pillai'),
('Kapoor'),('Paul'),('Arora'),('Sahu'),('Sen'),
('Krishnan'),('Kohli'),('Naik'),('Chatterjee'),
('Goyal'),('Malhotra'),('Shah'),('Trivedi'),
('Chopra'),('Khurana'),('Mir'),('Sadana'),
('Rastogi'),('Bhandari');

DECLARE @i INT = 1;

WHILE @i <= 7777
BEGIN
    DECLARE @fn VARCHAR(100) = (SELECT TOP 1 fn FROM @FirstNames ORDER BY NEWID());
    DECLARE @ln VARCHAR(100) = (SELECT TOP 1 ln FROM @LastNames ORDER BY NEWID());

    DECLARE @fullname VARCHAR(255) = @fn + ' ' + @ln;

    DECLARE @date DATE =
        DATEADD(DAY, ABS(CHECKSUM(NEWID())) % 731, '2024-01-01');
        -- 731 days = full range of 2024–2025

    INSERT INTO dbo.users (full_name, email, phone, role, is_active, created_at)
    VALUES (
        @fullname,
        LOWER(REPLACE(@fullname,' ','') + CAST(@i AS VARCHAR(10)) + '@example.com'),
        '9' + RIGHT('000000000' + CAST(ABS(CHECKSUM(NEWID())) % 1000000000 AS VARCHAR(10)), 9),
        'customer',
        1,
        @date
    );

    SET @i = @i + 1;
END
GO

SELECT * FROM dbo.users;



