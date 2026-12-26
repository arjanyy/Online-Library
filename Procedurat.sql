-- ============================================================
-- Procedurat_FINAL_v2.txt  (MySQL/MariaDB - phpMyAdmin)
-- Kërkesa:
-- - 2 procedura të ruajtura:
--   (1) shfaq të dhëna nga 1 tabelë
--   (2) shfaq të dhëna nga 2 tabela
-- - 1 funksion që kthen vlerë numerike (INT)
-- ============================================================

-- Procedura 1 (1 tabelë): Shfaq të gjithë librat
DELIMITER $$

CREATE PROCEDURE sp_get_all_books()
BEGIN
  SELECT
    book_id, title, isbn, section, total_copies, available_copies
  FROM books;
END$$

DELIMITER ;

-- Procedura 2 (2 tabela): Huazimet e një anëtari (loans + books)
DELIMITER $$

CREATE PROCEDURE sp_get_member_loans(IN p_member_id INT)
BEGIN
  SELECT
    l.loan_id,
    b.title,
    l.loan_date,
    l.due_date,
    l.return_date,
    l.fine_amount
  FROM loans l
  JOIN books b ON b.book_id = l.book_id
  WHERE l.member_id = p_member_id
  ORDER BY l.loan_date DESC;
END$$

DELIMITER ;

-- Funksion (INT): numri i ditëve overdue (0 nëse jo overdue)
DELIMITER $$

CREATE FUNCTION fn_overdue_days(p_due_date DATE, p_return_date DATE)
RETURNS INT
NO SQL
BEGIN
  DECLARE v_days INT;

  IF p_return_date IS NULL THEN
    SET v_days = GREATEST(DATEDIFF(CURDATE(), p_due_date), 0);
  ELSE
    SET v_days = GREATEST(DATEDIFF(p_return_date, p_due_date), 0);
  END IF;

  RETURN v_days;
END$$

DELIMITER ;

-- Test procedura
CALL sp_get_all_books();
CALL sp_get_member_loans(1);

-- Test funksion
SELECT fn_overdue_days('2025-03-01', '2025-03-05') AS overdue_days;
SELECT fn_overdue_days('2025-03-01', NULL) AS overdue_days_if_not_returned;
