/* ============================================================
   Pyetesoret_FINAL_v2.sql  (MySQL/MariaDB - phpMyAdmin)
   Rregullat:
   - 1 pyetësor: 1 tabelë
   - 2 pyetësorë: 2 tabela
   - 3 pyetësorë: 3 tabela
   - 1 pyetësor: >3 tabela
   TË GJITHË duhet të kenë: GROUP BY + HAVING + funksione agregate
   ============================================================ */

-- Q1 (1 tabelë) : loans -> numri i huazimeve sipas statusit (kthyer / jo)
SELECT
  CASE WHEN return_date IS NULL THEN 'NOT_RETURNED' ELSE 'RETURNED' END AS loan_status,
  COUNT(*) AS total_loans
FROM loans
GROUP BY loan_status
HAVING COUNT(*) > 0;

-- Q2 (2 tabela) : members + loans -> huazime aktive për çdo anëtar
SELECT
  m.member_id,
  m.name,
  COUNT(l.loan_id) AS active_loans
FROM members m
JOIN loans l ON l.member_id = m.member_id
WHERE l.return_date IS NULL
GROUP BY m.member_id, m.name
HAVING COUNT(l.loan_id) >= 1;

-- Q3 (2 tabela) : books + loans -> sa herë është huazuar secili libër
SELECT
  b.book_id,
  b.title,
  COUNT(l.loan_id) AS times_borrowed
FROM books b
JOIN loans l ON l.book_id = b.book_id
GROUP BY b.book_id, b.title
HAVING COUNT(l.loan_id) >= 1;

-- Q4 (3 tabela) : genres + book_genres + books -> numri i librave për çdo zhanër
SELECT
  g.genre_id,
  g.name AS genre_name,
  COUNT(DISTINCT bg.book_id) AS num_books
FROM genres g
JOIN book_genres bg ON bg.genre_id = g.genre_id
JOIN books b ON b.book_id = bg.book_id
GROUP BY g.genre_id, g.name
HAVING COUNT(DISTINCT bg.book_id) >= 1;

-- Q5 (3 tabela) : authors + book_authors + books -> numri i librave për çdo autor
SELECT
  a.author_id,
  a.name AS author_name,
  COUNT(DISTINCT ba.book_id) AS num_books
FROM authors a
JOIN book_authors ba ON ba.author_id = a.author_id
JOIN books b ON b.book_id = ba.book_id
GROUP BY a.author_id, a.name
HAVING COUNT(DISTINCT ba.book_id) >= 1;

-- Q6 (3 tabela) : members + loans + books -> shuma e gjobave për anëtar
SELECT
  m.member_id,
  m.name,
  SUM(l.fine_amount) AS total_fines
FROM members m
JOIN loans l ON l.member_id = m.member_id
JOIN books b ON b.book_id = l.book_id
GROUP BY m.member_id, m.name
HAVING SUM(l.fine_amount) > 0;

-- Q7 (>3 tabela) : loans + books + book_genres + genres -> raport mujor sipas zhanrit
SELECT
  YEAR(l.loan_date)  AS loan_year,
  MONTH(l.loan_date) AS loan_month,
  g.name             AS genre_name,
  COUNT(*)           AS total_loans
FROM loans l
JOIN books b        ON b.book_id = l.book_id
JOIN book_genres bg ON bg.book_id = b.book_id
JOIN genres g       ON g.genre_id = bg.genre_id
GROUP BY YEAR(l.loan_date), MONTH(l.loan_date), g.genre_id, g.name
HAVING COUNT(*) > 0
ORDER BY loan_year, loan_month, genre_name;
