-- ============================================================
-- TASK 1: LIBRARY MANAGEMENT DATABASE
-- SQL Internship Project
-- DBMS: MySQL 8+
-- Level: Intermediate
-- ============================================================

DROP DATABASE IF EXISTS library_management;
CREATE DATABASE library_management;
USE library_management;

-- ============================================================
-- 1. TABLES
-- ============================================================

CREATE TABLE authors (
    author_id INT PRIMARY KEY AUTO_INCREMENT,
    author_name VARCHAR(100) NOT NULL,
    country VARCHAR(80)
);

CREATE TABLE publishers (
    publisher_id INT PRIMARY KEY AUTO_INCREMENT,
    publisher_name VARCHAR(120) NOT NULL,
    city VARCHAR(80)
);

CREATE TABLE categories (
    category_id INT PRIMARY KEY AUTO_INCREMENT,
    category_name VARCHAR(80) NOT NULL UNIQUE
);

CREATE TABLE books (
    book_id INT PRIMARY KEY AUTO_INCREMENT,
    isbn VARCHAR(20) NOT NULL UNIQUE,
    title VARCHAR(200) NOT NULL,
    author_id INT NOT NULL,
    publisher_id INT,
    category_id INT,
    publication_year YEAR,
    total_copies INT NOT NULL DEFAULT 1,
    available_copies INT NOT NULL DEFAULT 1,
    FOREIGN KEY (author_id) REFERENCES authors(author_id),
    FOREIGN KEY (publisher_id) REFERENCES publishers(publisher_id),
    FOREIGN KEY (category_id) REFERENCES categories(category_id),
    CHECK (total_copies >= 0),
    CHECK (available_copies >= 0 AND available_copies <= total_copies)
);

CREATE TABLE members (
    member_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20),
    address VARCHAR(255),
    membership_date DATE NOT NULL,
    status ENUM('ACTIVE', 'INACTIVE') DEFAULT 'ACTIVE'
);

CREATE TABLE staff (
    staff_id INT PRIMARY KEY AUTO_INCREMENT,
    staff_name VARCHAR(120) NOT NULL,
    email VARCHAR(150) UNIQUE,
    phone VARCHAR(20),
    role VARCHAR(60) DEFAULT 'Librarian'
);

CREATE TABLE loans (
    loan_id INT PRIMARY KEY AUTO_INCREMENT,
    book_id INT NOT NULL,
    member_id INT NOT NULL,
    staff_id INT,
    issue_date DATE NOT NULL,
    due_date DATE NOT NULL,
    return_date DATE NULL,
    fine DECIMAL(10,2) DEFAULT 0.00,
    status ENUM('ISSUED', 'RETURNED', 'OVERDUE') DEFAULT 'ISSUED',
    FOREIGN KEY (book_id) REFERENCES books(book_id),
    FOREIGN KEY (member_id) REFERENCES members(member_id),
    FOREIGN KEY (staff_id) REFERENCES staff(staff_id),
    CHECK (due_date >= issue_date),
    CHECK (fine >= 0)
);

-- ============================================================
-- 2. SAMPLE DATA
-- ============================================================

INSERT INTO authors (author_name, country) VALUES
('George Orwell', 'United Kingdom'),
('J.K. Rowling', 'United Kingdom'),
('R.K. Narayan', 'India'),
('A.P.J. Abdul Kalam', 'India'),
('Yuval Noah Harari', 'Israel'),
('Stephen Hawking', 'United Kingdom');

INSERT INTO publishers (publisher_name, city) VALUES
('Penguin Random House', 'New Delhi'),
('Oxford University Press', 'New Delhi'),
('HarperCollins', 'Mumbai'),
('Bloomsbury', 'London');

INSERT INTO categories (category_name) VALUES
('Fiction'),
('Science'),
('Biography'),
('History'),
('Technology'),
('Education');

INSERT INTO books
(isbn, title, author_id, publisher_id, category_id, publication_year, total_copies, available_copies)
VALUES
('9780451524935', '1984', 1, 1, 1, 1949, 5, 3),
('9780747532743', 'Harry Potter and the Philosopher''s Stone', 2, 4, 1, 1997, 4, 3),
('9788185986173', 'Malgudi Days', 3, 1, 1, 1943, 3, 2),
('9788173711466', 'Wings of Fire', 4, 2, 3, 1999, 6, 5),
('9780062316097', 'Sapiens', 5, 3, 4, 2011, 4, 4),
('9780553380163', 'A Brief History of Time', 6, 1, 2, 1988, 3, 2),
('9780131103627', 'The C Programming Language', 1, 2, 5, 1978, 2, 2),
('9780132350884', 'Clean Code', 4, 2, 5, 2008, 5, 5);

INSERT INTO members
(full_name, email, phone, address, membership_date, status)
VALUES
('Rahul Sharma', 'rahul@example.com', '9876543210', 'Delhi', '2025-01-10', 'ACTIVE'),
('Priya Singh', 'priya@example.com', '9876543211', 'Lucknow', '2025-02-15', 'ACTIVE'),
('Aman Verma', 'aman@example.com', '9876543212', 'Dehradun', '2025-03-20', 'ACTIVE'),
('Neha Gupta', 'neha@example.com', '9876543213', 'Jaipur', '2025-04-05', 'ACTIVE'),
('Rohit Kumar', 'rohit@example.com', '9876543214', 'Gorakhpur', '2025-05-12', 'INACTIVE');

INSERT INTO staff (staff_name, email, phone, role) VALUES
('Anita Sharma', 'anita.library@example.com', '9000000001', 'Head Librarian'),
('Vikas Mehta', 'vikas.library@example.com', '9000000002', 'Librarian');

INSERT INTO loans
(book_id, member_id, staff_id, issue_date, due_date, return_date, fine, status)
VALUES
(1, 1, 1, '2026-08-01', '2026-08-15', NULL, 0.00, 'ISSUED'),
(2, 2, 2, '2026-07-20', '2026-08-03', '2026-08-02', 0.00, 'RETURNED'),
(4, 3, 1, '2026-07-25', '2026-08-08', NULL, 20.00, 'OVERDUE'),
(6, 4, 2, '2026-08-05', '2026-08-19', NULL, 0.00, 'ISSUED'),
(3, 1, 1, '2026-07-01', '2026-07-15', '2026-07-18', 30.00, 'RETURNED'),
(5, 5, 2, '2026-06-10', '2026-06-24', '2026-06-22', 0.00, 'RETURNED');

-- ============================================================
-- 3. BASIC QUERIES
-- ============================================================

-- Display all books
SELECT * FROM books;

-- Display all active members
SELECT * FROM members
WHERE status = 'ACTIVE';

-- Display books with available copies
SELECT title, total_copies, available_copies
FROM books
WHERE available_copies > 0;

-- Find books published after 2000
SELECT title, publication_year
FROM books
WHERE publication_year > 2000;

-- Search books by title
SELECT *
FROM books
WHERE title LIKE '%History%';

-- ============================================================
-- 4. JOIN QUERIES
-- ============================================================

-- Books with author, publisher and category
SELECT
    b.book_id,
    b.title,
    a.author_name,
    p.publisher_name,
    c.category_name,
    b.publication_year
FROM books b
JOIN authors a ON b.author_id = a.author_id
LEFT JOIN publishers p ON b.publisher_id = p.publisher_id
LEFT JOIN categories c ON b.category_id = c.category_id
ORDER BY b.title;

-- Current issued/overdue books with member details
SELECT
    l.loan_id,
    b.title,
    m.full_name,
    l.issue_date,
    l.due_date,
    l.status
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.status IN ('ISSUED', 'OVERDUE')
ORDER BY l.due_date;

-- Complete loan history
SELECT
    l.loan_id,
    m.full_name AS member,
    b.title AS book,
    l.issue_date,
    l.due_date,
    l.return_date,
    l.fine,
    l.status
FROM loans l
JOIN members m ON l.member_id = m.member_id
JOIN books b ON l.book_id = b.book_id
ORDER BY l.issue_date DESC;

-- ============================================================
-- 5. AGGREGATE / REPORTING QUERIES
-- ============================================================

-- Number of books in each category
SELECT
    c.category_name,
    COUNT(b.book_id) AS number_of_titles
FROM categories c
LEFT JOIN books b ON c.category_id = b.category_id
GROUP BY c.category_id, c.category_name
ORDER BY number_of_titles DESC;

-- Most borrowed books
SELECT
    b.title,
    COUNT(l.loan_id) AS times_borrowed
FROM books b
LEFT JOIN loans l ON b.book_id = l.book_id
GROUP BY b.book_id, b.title
ORDER BY times_borrowed DESC;

-- Members with number of books borrowed
SELECT
    m.member_id,
    m.full_name,
    COUNT(l.loan_id) AS books_borrowed
FROM members m
LEFT JOIN loans l ON m.member_id = l.member_id
GROUP BY m.member_id, m.full_name
ORDER BY books_borrowed DESC;

-- Total fine collected/recorded
SELECT SUM(fine) AS total_fine
FROM loans;

-- Members who have paid/accumulated fine
SELECT
    m.full_name,
    SUM(l.fine) AS total_fine
FROM members m
JOIN loans l ON m.member_id = l.member_id
WHERE l.fine > 0
GROUP BY m.member_id, m.full_name
ORDER BY total_fine DESC;

-- ============================================================
-- 6. SUBQUERY
-- ============================================================

-- Books borrowed more than the average number of times
SELECT title
FROM books
WHERE book_id IN (
    SELECT book_id
    FROM loans
    GROUP BY book_id
    HAVING COUNT(*) > (
        SELECT AVG(borrow_count)
        FROM (
            SELECT COUNT(*) AS borrow_count
            FROM loans
            GROUP BY book_id
        ) AS loan_counts
    )
);

-- Members who have never borrowed a book
SELECT m.member_id, m.full_name
FROM members m
WHERE NOT EXISTS (
    SELECT 1
    FROM loans l
    WHERE l.member_id = m.member_id
);

-- ============================================================
-- 7. VIEW
-- ============================================================

CREATE OR REPLACE VIEW active_loans_view AS
SELECT
    l.loan_id,
    b.title,
    m.full_name AS member_name,
    m.email,
    l.issue_date,
    l.due_date,
    l.status
FROM loans l
JOIN books b ON l.book_id = b.book_id
JOIN members m ON l.member_id = m.member_id
WHERE l.status IN ('ISSUED', 'OVERDUE');

SELECT * FROM active_loans_view;

-- ============================================================
-- 8. STORED PROCEDURE
-- ============================================================

DELIMITER //

CREATE PROCEDURE GetMemberLoanHistory(IN p_member_id INT)
BEGIN
    SELECT
        l.loan_id,
        b.title,
        l.issue_date,
        l.due_date,
        l.return_date,
        l.fine,
        l.status
    FROM loans l
    JOIN books b ON l.book_id = b.book_id
    WHERE l.member_id = p_member_id
    ORDER BY l.issue_date DESC;
END //

DELIMITER ;

-- Example:
-- CALL GetMemberLoanHistory(1);

-- ============================================================
-- 9. INDEXES
-- ============================================================

CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_members_name ON members(full_name);
CREATE INDEX idx_loans_status ON loans(status);
CREATE INDEX idx_loans_due_date ON loans(due_date);

-- ============================================================
-- END OF LIBRARY MANAGEMENT DATABASE PROJECT
-- ============================================================
