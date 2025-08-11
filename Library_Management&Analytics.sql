-- ------------------------------------------------------
-- 📚 Library Management System - MySQL Project
-- Author: Your Name
-- Description: Intermediate-level SQL project with schema, sample data, and queries.
-- ------------------------------------------------------

-- 1️⃣ Create Database
CREATE DATABASE IF NOT EXISTS library_db;
USE library_db;

-- 2️⃣ Create Tables
-- Table for Authors
CREATE TABLE Authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    country VARCHAR(50)
);

-- Table for Genres
CREATE TABLE Genres (
    genre_id INT PRIMARY KEY AUTO_INCREMENT,
    genre_name VARCHAR(50) NOT NULL
);

-- Table for Books
CREATE TABLE Books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    title VARCHAR(150) NOT NULL,
    author_id INT,
    genre_id INT,
    published_year INT,
    copies_available INT,
    FOREIGN KEY (author_id) REFERENCES Authors(author_id),
    FOREIGN KEY (genre_id) REFERENCES Genres(genre_id)
);

-- Table for Members
CREATE TABLE Members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    join_date DATE,
    email VARCHAR(100),
    phone VARCHAR(15)
);

-- Table for Borrow Records
CREATE TABLE Borrow_Records (
    borrow_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT,
    member_id INT,
    borrow_date DATE,
    return_date DATE,
    due_date DATE,
    FOREIGN KEY (book_id) REFERENCES Books(book_id),
    FOREIGN KEY (member_id) REFERENCES Members(member_id)
);

-- 3️⃣ Insert Sample Data
-- Authors
INSERT INTO Authors (name, country) VALUES
('J.K. Rowling', 'UK'),
('George R.R. Martin', 'USA'),
('Agatha Christie', 'UK'),
('Chetan Bhagat', 'India'),
('Dan Brown', 'USA'),
('Ruskin Bond', 'India');

-- Genres
INSERT INTO Genres (genre_name) VALUES
('Fantasy'),
('Mystery'),
('Thriller'),
('Romance'),
('Adventure'),
('Historical Fiction');

-- Books
INSERT INTO Books (title, author_id, genre_id, published_year, copies_available) VALUES
('Harry Potter and the Sorcerer''s Stone', 1, 1, 1997, 5),
('Harry Potter and the Chamber of Secrets', 1, 1, 1998, 4),
('A Game of Thrones', 2, 1, 1996, 3),
('Murder on the Orient Express', 3, 2, 1934, 4),
('2 States', 4, 4, 2009, 2),
('The Da Vinci Code', 5, 3, 2003, 6),
('Angels and Demons', 5, 3, 2000, 5),
('The Blue Umbrella', 6, 5, 1974, 3);

-- Members
INSERT INTO Members (name, join_date, email, phone) VALUES
('Alice Johnson', '2024-01-15', 'alice@example.com', '9876543210'),
('Bob Smith', '2024-02-10', 'bob@example.com', '9123456780'),
('Charlie Brown', '2024-03-05', 'charlie@example.com', '9988776655'),
('David Miller', '2024-04-20', 'david@example.com', '9001122334'),
('Evelyn Clark', '2024-05-01', 'evelyn@example.com', '9112233445');

-- Borrow Records
INSERT INTO Borrow_Records (book_id, member_id, borrow_date, return_date, due_date) VALUES
(1, 1, '2024-05-01', '2024-05-10', '2024-05-15'),
(3, 2, '2024-05-05', NULL, '2024-05-19'),
(4, 3, '2024-05-07', '2024-05-14', '2024-05-21'),
(5, 1, '2024-05-09', NULL, '2024-05-23'),
(2, 4, '2024-05-15', NULL, '2024-05-29'),
(6, 5, '2024-05-18', '2024-05-25', '2024-06-01'),
(7, 2, '2024-05-20', NULL, '2024-06-03');

-- ------------------------------------------------------
-- 📊 QUERIES
-- ------------------------------------------------------

-- 1️⃣ View all books
SELECT * FROM Books;

-- 2️⃣ Find all books by a specific author (e.g., J.K. Rowling)
SELECT b.title, a.name AS author
FROM Books b
JOIN Authors a ON b.author_id = a.author_id
WHERE a.name = 'J.K. Rowling';

-- 3️⃣ List members who borrowed books in May 2024
SELECT DISTINCT m.name
FROM Members m
JOIN Borrow_Records br ON m.member_id = br.member_id
WHERE MONTH(br.borrow_date) = 5 AND YEAR(br.borrow_date) = 2024;

-- 4️⃣ Count how many books each author has in the library
SELECT a.name AS author, COUNT(b.book_id) AS total_books
FROM Authors a
JOIN Books b ON a.author_id = b.author_id
GROUP BY a.name;

-- 5️⃣ Show books that have available copies > 2
SELECT title, copies_available
FROM Books
WHERE copies_available > 2;

-- 6️⃣ Top 5 most borrowed books
SELECT b.title, COUNT(*) AS borrow_count
FROM Borrow_Records br
JOIN Books b ON br.book_id = b.book_id
GROUP BY b.title
ORDER BY borrow_count DESC
LIMIT 5;

-- 7️⃣ Most active members (Top 3)
SELECT m.name, COUNT(*) AS total_borrows
FROM Borrow_Records br
JOIN Members m ON br.member_id = m.member_id
GROUP BY m.name
ORDER BY total_borrows DESC
LIMIT 3;

-- 8️⃣ Books borrowed but not yet returned
SELECT m.name AS member_name, b.title AS book_title, br.borrow_date, br.due_date
FROM Borrow_Records br
JOIN Members m ON br.member_id = m.member_id
JOIN Books b ON br.book_id = b.book_id
WHERE br.return_date IS NULL;

-- 9️⃣ Late returns (Returned after due date)
SELECT m.name AS member_name, b.title AS book_title, br.borrow_date, br.return_date, br.due_date
FROM Borrow_Records br
JOIN Members m ON br.member_id = m.member_id
JOIN Books b ON br.book_id = b.book_id
WHERE br.return_date > br.due_date;

-- 🔟 Number of books per genre
SELECT g.genre_name, COUNT(b.book_id) AS total_books
FROM Genres g
JOIN Books b ON g.genre_id = b.genre_id
GROUP BY g.genre_name;

-- ------------------------------------------------------
-- 🛠 ADVANCED FEATURES
-- ------------------------------------------------------

-- View for overdue books
CREATE OR REPLACE VIEW Overdue_Books AS
SELECT m.name AS member_name, b.title, br.due_date
FROM Borrow_Records br
JOIN Members m ON br.member_id = m.member_id
JOIN Books b ON br.book_id = b.book_id
WHERE br.return_date IS NULL AND br.due_date < CURDATE();

-- Trigger: Reduce book copies after borrowing
DELIMITER //
CREATE TRIGGER reduce_copies_after_borrow
AFTER INSERT ON Borrow_Records
FOR EACH ROW
BEGIN
    UPDATE Books
    SET copies_available = copies_available - 1
    WHERE book_id = NEW.book_id;
END;
//
DELIMITER ;

-- Stored Procedure: Borrow a book
DELIMITER //
CREATE PROCEDURE BorrowBook(IN memberId INT, IN bookId INT)
BEGIN
    DECLARE available_copies INT;
    SELECT copies_available INTO available_copies FROM Books WHERE book_id = bookId;

    IF available_copies > 0 THEN
        INSERT INTO Borrow_Records (book_id, member_id, borrow_date, due_date)
        VALUES (bookId, memberId, CURDATE(), DATE_ADD(CURDATE(), INTERVAL 14 DAY));
    ELSE
        SELECT 'No copies available' AS message;
    END IF;
END;
//
DELIMITER ;
