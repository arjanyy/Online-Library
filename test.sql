START TRANSACTION;
INSERT INTO books (title,isbn,section,total_copies,available_copies)
VALUES ('Test','demo-test-001','Demo',1,1);
SET @book = LAST_INSERT_ID();
INSERT INTO loans (book_id,member_id,loan_date,due_date)
VALUES (@book,1,'2025-03-01','2025-03-01');
INSERT INTO reservations (book_id,member_id,reservation_date)
VALUES (@book,2,'2025-03-02');
UPDATE loans SET return_date = '2025-03-17' WHERE book_id = @book;
SELECT due_date='2025-03-15' AS due_ok, fine_amount=1 AS fine_ok,
  available_copies=1 AS copies_ok, r.status='CLEARED' AS reservation_ok
FROM loans JOIN books USING(book_id) JOIN reservations r USING(book_id)
WHERE book_id=@book;
ROLLBACK;
