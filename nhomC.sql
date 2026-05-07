CREATE DATABASE QLThuVien;
USE QLThuVien;

CREATE TABLE Category (
    CategoryID VARCHAR(5) PRIMARY KEY,
    CategoryName VARCHAR(50)
);

CREATE TABLE Book (
    BookID VARCHAR(6) PRIMARY KEY,
    Title VARCHAR(100),
    Author VARCHAR(50),
    PublishYear INT,
    CategoryID VARCHAR(5),
    
    FOREIGN KEY (CategoryID)
    REFERENCES Category(CategoryID)
);

CREATE TABLE Reader (
    ReaderID VARCHAR(6) PRIMARY KEY,
    FullName VARCHAR(50),
    Gender VARCHAR(10),
    Phone VARCHAR(15)
);

CREATE TABLE Borrow (
    ReaderID VARCHAR(6),
    BookID VARCHAR(6),
    BorrowDate DATE,
    ReturnDate DATE,
    FineAmount DECIMAL(8,2),

    PRIMARY KEY (ReaderID, BookID),

    FOREIGN KEY (ReaderID)
    REFERENCES Reader(ReaderID),

    FOREIGN KEY (BookID)
    REFERENCES Book(BookID)
);

INSERT INTO Category
VALUES
('C0001', 'Science'),
('C0002', 'Novel'),
('C0003', 'History' , ); 

INSERT INTO Book
VALUES
('B00001', 'Physics Basic', 'Tom', 2020, 'C0001'),
('B00002', 'Chemistry 101', 'David', 2021, 'C0001'),
('B00003', 'Harry Potter', 'Rowling', 2005, 'C0002'),
('B00004', 'World War II', 'John', 2018, 'C0003');

INSERT INTO Reader
VALUES
('R00001', 'Nguyen Van A', 'Male', '0988888888'),
('R00002', 'Tran Thi B', 'Female', '0977777777');

INSERT INTO Borrow
VALUES
('R00001', 'B00001', '2025-05-01', '2025-05-10', 100000),
('R00001', 'B00002', '2025-05-02', '2025-05-11', 200000),
('R00002', 'B00001', '2025-05-03', '2025-05-12', 150000),
('R00002', 'B00003', '2025-05-04', '2025-05-13', 50000);


-- CÂU 1
CREATE VIEW ViewBookBasic AS
SELECT 
    b.BookID,
    b.Title,
    c.CategoryName
FROM Book b
JOIN Category c
ON b.CategoryID = c.CategoryID;

-- TRUY VẤN VIEW
SELECT * FROM ViewBookBasic;


CREATE INDEX idxTitle
ON Book(Title);



DROP PROCEDURE IF EXISTS GetScienceBooks;

DELIMITER //

CREATE PROCEDURE GetScienceBooks()
BEGIN

    SELECT 
        b.BookID,
        b.Title,
        b.Author,
        c.CategoryName
    FROM Book b
    JOIN Category c
    ON b.CategoryID = c.CategoryID
    WHERE c.CategoryName = 'Science';

END //

DELIMITER ;

-- GỌI PROCEDURE
CALL GetScienceBooks();

-- PHẦN B

-- CÂU 4A
CREATE VIEW ViewBookCountByCategory AS
SELECT 
    c.CategoryName,
    COUNT(b.BookID) AS TotalBooks
FROM Category c
LEFT JOIN Book b
ON c.CategoryID = b.CategoryID
GROUP BY c.CategoryName;

-- XEM VIEW
SELECT * FROM ViewBookCountByCategory;

-- CÂU 4B

SELECT *
FROM ViewBookCountByCategory
WHERE TotalBooks = (
    SELECT MAX(TotalBooks)
    FROM ViewBookCountByCategory
);
-- CÂU 5A

DROP PROCEDURE IF EXISTS GetMostBorrowedBook;

DELIMITER //

CREATE PROCEDURE GetMostBorrowedBook(
    IN varCategoryID VARCHAR(5)
)
BEGIN

    SELECT 
        b.BookID,
        b.Title,
        COUNT(br.BookID) AS TotalBorrow
    FROM Book b
    JOIN Borrow br
    ON b.BookID = br.BookID
    WHERE b.CategoryID = varCategoryID
    GROUP BY b.BookID, b.Title
    ORDER BY TotalBorrow DESC
    LIMIT 1;

END //

DELIMITER ;

-- CÂU 5B
CALL GetMostBorrowedBook('C0001');


-- CÂU 6A
CREATE VIEW ViewScienceBorrow AS
SELECT 
    br.ReaderID,
    br.BookID,
    br.BorrowDate,
    br.ReturnDate,
    br.FineAmount
FROM Borrow br
JOIN Book b
ON br.BookID = b.BookID
JOIN Category c
ON b.CategoryID = c.CategoryID
WHERE c.CategoryName = 'Science'
WITH CHECK OPTION;

-- KIỂM TRA VIEW
SELECT * FROM ViewScienceBorrow;


DROP PROCEDURE IF EXISTS UpdateFineScience;

DELIMITER //

CREATE PROCEDURE UpdateFineScience(
    IN varReaderID VARCHAR(6),
    IN varBookID VARCHAR(6),
    INOUT inoutFineAmount DECIMAL(8,2)
)
BEGIN

    -- KIỂM TRA TIỀN PHẠT
    IF inoutFineAmount > 500000 THEN
        SET inoutFineAmount = 500000;
    END IF;

    -- CẬP NHẬT QUA VIEW
    UPDATE ViewScienceBorrow
    SET FineAmount = inoutFineAmount
    WHERE ReaderID = varReaderID
    AND BookID = varBookID;

END //

DELIMITER ;



SET @newFine = 700000;

CALL UpdateFineScience(
    'R00001',
    'B00001',
    @newFine
);

-- XEM GIÁ TRỊ SAU KHI UPDATE
SELECT @newFine AS NewFineAmount;

-- KIỂM TRA VIEW
SELECT * FROM ViewScienceBorrow;