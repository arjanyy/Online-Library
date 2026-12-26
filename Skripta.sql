CREATE DATABASE online_library;

USE online_library;


CREATE TABLE members (
  member_id          INT AUTO_INCREMENT PRIMARY KEY,
  name               VARCHAR(100) NOT NULL,
  email              VARCHAR(150) NOT NULL UNIQUE,
  membership_start   DATE NOT NULL,
  membership_expiry  DATE NOT NULL,
  membership_type    ENUM('REGULAR','PREMIUM') NOT NULL DEFAULT 'REGULAR',
  status             ENUM('ACTIVE','INACTIVE') NOT NULL DEFAULT 'ACTIVE',
  premium_fee        DECIMAL(10,2) NOT NULL DEFAULT 0.00
);

CREATE TABLE authors (
  author_id     INT AUTO_INCREMENT PRIMARY KEY,
  name          VARCHAR(120) NOT NULL,
  nationality   VARCHAR(80),
  year_of_birth INT
);


CREATE TABLE genres (
  genre_id INT AUTO_INCREMENT PRIMARY KEY,
  name     VARCHAR(60) NOT NULL UNIQUE
);


CREATE TABLE books (
  book_id          INT AUTO_INCREMENT PRIMARY KEY,
  title            VARCHAR(220) NOT NULL,
  isbn             VARCHAR(20) NOT NULL UNIQUE,
  section          VARCHAR(60) NOT NULL,
  total_copies     INT NOT NULL,
  available_copies INT NOT NULL
); 


CREATE TABLE book_authors (
  book_id   INT NOT NULL,
  author_id INT NOT NULL,
  PRIMARY KEY (book_id, author_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (author_id) REFERENCES authors(author_id)
    ON DELETE CASCADE ON UPDATE CASCADE
); 


CREATE TABLE book_genres (
  book_id  INT NOT NULL,
  genre_id INT NOT NULL,
  PRIMARY KEY (book_id, genre_id),
  FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (genre_id) REFERENCES genres(genre_id)
    ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE TABLE loans (
  loan_id     INT AUTO_INCREMENT PRIMARY KEY,
  book_id     INT NOT NULL,
  member_id   INT NOT NULL,
  loan_date   DATE NOT NULL,
  due_date    DATE NOT NULL,
  return_date DATE NULL,
  fine_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE RESTRICT ON UPDATE CASCADE
); 


CREATE TABLE reservations (
  reservation_id    INT AUTO_INCREMENT PRIMARY KEY,
  book_id           INT NOT NULL,
  member_id         INT NOT NULL,
  reservation_date  DATE NOT NULL,
  status            ENUM('ACTIVE','CLEARED','CANCELLED') NOT NULL DEFAULT 'ACTIVE',
  notification_sent TINYINT(1) NOT NULL DEFAULT 0,
  FOREIGN KEY (book_id) REFERENCES books(book_id)
    ON DELETE CASCADE ON UPDATE CASCADE,
  FOREIGN KEY (member_id) REFERENCES members(member_id)
    ON DELETE CASCADE ON UPDATE CASCADE
); 




INSERT INTO members (name,email,membership_start,membership_expiry,membership_type,status,premium_fee) VALUES
('Arben Hoxha','arben@example.com','2025-01-10','2026-01-09','REGULAR','ACTIVE',0.00),
('Elira Berisha','elira@example.com','2025-02-01','2026-01-31','PREMIUM','ACTIVE',25.00),
('Driton Krasniqi','driton@example.com','2024-05-15','2025-05-14','REGULAR','INACTIVE',0.00),
('Blerina Gashi','blerina@example.com','2025-03-01','2026-02-28','REGULAR','ACTIVE',0.00),
('Luan Maliqi','luan@example.com','2025-01-20','2026-01-19','PREMIUM','ACTIVE',25.00),
('Arta Kelmendi','arta@example.com','2024-11-10','2025-11-09','REGULAR','ACTIVE',0.00),
('Gezim Kurti','gezim@example.com','2025-02-15','2026-02-14','PREMIUM','ACTIVE',25.00),
('Nora Dema','nora@example.com','2025-03-05','2026-03-04','REGULAR','ACTIVE',0.00),
('Besnik Rama','besnik@example.com','2024-09-01','2025-08-31','REGULAR','INACTIVE',0.00),
('Rita Kola','rita@example.com','2025-01-05','2026-01-04','PREMIUM','ACTIVE',25.00);


INSERT INTO authors (name,nationality,year_of_birth) VALUES
('J.K. Rowling','British',1965),
('George R.R. Martin','American',1948),
('Robert C. Martin','American',1952),
('J.R.R. Tolkien','British',1892),
('Stephen King','American',1947),
('Isaac Asimov','American',1920),
('Dan Brown','American',1964),
('Paulo Coelho','Brazilian',1947),
('Agatha Christie','British',1890),
('Mark Twain','American',1835);


INSERT INTO genres (name) VALUES
('Fantasy'),
('Science Fiction'),
('Programming'),
('Database'),
('Horror'),
('Mystery'),
('Romance'),
('History'),
('Philosophy'),
('Biography');


INSERT INTO books (title,isbn,section,total_copies,available_copies) VALUES
('Harry Potter and the Philosopher''s Stone','9780747532699','Fantasy',5,3),
('A Game of Thrones','9780553103540','Fantasy',4,1),
('Clean Code','9780132350884','Programming',3,2),
('The Lord of the Rings','9780618640157','Fantasy',2,0),
('Database System Concepts','9780073523323','Database',3,3),
('It','9781501142970','Horror',4,4),
('Foundation','9780553293357','Science Fiction',5,5),
('The Da Vinci Code','9780307474278','Mystery',6,5),
('The Alchemist','9780061122415','Romance',3,2),
('Murder on the Orient Express','9780007119318','Mystery',2,1);


INSERT INTO book_authors (book_id,author_id) VALUES
(1,1),(2,2),(3,3),(4,4),(5,3),(6,5),(7,6),(8,7),(9,8),(10,9);

INSERT INTO book_genres (book_id,genre_id) VALUES
(1,1),(2,1),(3,3),(4,1),(5,4),(6,5),(7,2),(8,6),(9,7),(10,6);


INSERT INTO loans (book_id,member_id,loan_date,due_date,return_date,fine_amount) VALUES
(1,1,'2025-03-01','2025-03-15','2025-03-16',0.50),
(2,1,'2025-03-20','2025-04-03',NULL,0.00),
(4,2,'2025-03-05','2025-03-26','2025-03-25',0.00),
(3,2,'2025-03-10','2025-03-31',NULL,0.00),
(5,4,'2025-02-15','2025-03-01','2025-03-10',4.50),
(6,5,'2025-03-02','2025-03-23',NULL,0.00),
(7,6,'2025-02-28','2025-03-14',NULL,3.00),
(8,7,'2025-03-05','2025-03-26','2025-03-30',2.00),
(9,8,'2025-03-08','2025-03-22',NULL,0.00),
(10,10,'2025-03-01','2025-03-22','2025-03-18',0.00);


INSERT INTO reservations (book_id,member_id,reservation_date,status,notification_sent) VALUES
(4,1,'2025-02-20','CLEARED',1),
(4,3,'2025-03-10','ACTIVE',0),
(2,2,'2025-03-22','ACTIVE',0),
(1,5,'2025-03-01','CLEARED',1),
(6,4,'2025-03-12','ACTIVE',0),
(7,6,'2025-03-15','ACTIVE',0),
(8,7,'2025-03-18','ACTIVE',0),
(9,8,'2025-03-19','CANCELLED',0),
(10,9,'2025-03-05','ACTIVE',0),
(3,10,'2025-03-21','ACTIVE',0);


-- ALTER: shto fushë
ALTER TABLE members
ADD COLUMN phone VARCHAR(20) NULL;

-- UPDATE: përditëso një të dhënë (pika 15)
UPDATE members
SET email = 'arben.hoxha@example.com'
WHERE member_id = 1;

-- DELETE: fshi një rresht
DELETE FROM reservations
WHERE reservation_id = 8;



