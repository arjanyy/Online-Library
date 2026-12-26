-- /* ============================================================
--    Triggers_FINAL_v2.sql (MySQL/MariaDB - phpMyAdmin)
--    Trigger-at janë të thjeshtuar, pa konflikte (1 trigger për event/tabelë).
--    Përfshijnë:
--    - due_date 14/21 sipas membership_type
--    - një libër vetëm një huazim aktiv në një kohë
--    - rezervim vetëm kur available_copies = 0
--    - fine 0.50$/ditë kur kthehet libri
--    - update i available_copies (ulje në huazim, rritje në kthim)
--    - pastrim i rezervimit më të vjetër ACTIVE kur libri bëhet available
--    ============================================================ */

DELIMITER ;

-- loans BEFORE INSERT: kontroll + due_date + ul available_copies
DELIMITER $$

DROP TRIGGER IF EXISTS trg_loans_before_insert $$
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans
FOR EACH ROW
BEGIN
  DECLARE v_type VARCHAR(10);
  DECLARE v_avail INT;

  SELECT available_copies INTO v_avail
  FROM books
  WHERE book_id = NEW.book_id
  LIMIT 1;

  IF v_avail IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Book not found.';
  END IF;

  IF v_avail <= 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='No available copies to loan.';
  END IF;

  IF EXISTS (
    SELECT 1 FROM loans
    WHERE book_id = NEW.book_id AND return_date IS NULL
  ) THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Book already on active loan.';
  END IF;

  SELECT membership_type INTO v_type
  FROM members
  WHERE member_id = NEW.member_id
  LIMIT 1;

  IF v_type = 'PREMIUM' THEN
    SET NEW.due_date = DATE_ADD(NEW.loan_date, INTERVAL 21 DAY);
  ELSE
    SET NEW.due_date = DATE_ADD(NEW.loan_date, INTERVAL 14 DAY);
  END IF;

  UPDATE books
  SET available_copies = available_copies - 1
  WHERE book_id = NEW.book_id;
END$$

DELIMITER ;

-- loans BEFORE UPDATE: return_date -> fine + rrit available_copies
DELIMITER $$

DROP TRIGGER IF EXISTS trg_loans_before_update $$
CREATE TRIGGER trg_loans_before_update
BEFORE UPDATE ON loans
FOR EACH ROW
BEGIN
  DECLARE overdue_days INT;

  IF NEW.return_date IS NOT NULL
     AND OLD.return_date IS NULL THEN

    SET overdue_days = GREATEST(DATEDIFF(NEW.return_date, OLD.due_date), 0);
    SET NEW.fine_amount = overdue_days * 0.50;

    UPDATE books
    SET available_copies = available_copies + 1
    WHERE book_id = OLD.book_id;
  END IF;
END$$

DELIMITER ;

-- reservations BEFORE INSERT: lejo vetëm kur available_copies = 0
DELIMITER $$

DROP TRIGGER IF EXISTS trg_reservations_before_insert $$
CREATE TRIGGER trg_reservations_before_insert
BEFORE INSERT ON reservations
FOR EACH ROW
BEGIN
  DECLARE v_avail INT;

  SELECT available_copies INTO v_avail
  FROM books
  WHERE book_id = NEW.book_id
  LIMIT 1;

  IF v_avail IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Book not found.';
  END IF;

  IF v_avail > 0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Reservation allowed only when no copies available.';
  END IF;
END$$

DELIMITER ;

-- books AFTER UPDATE: kur available_copies rritet -> pastro rezervimin më të vjetër ACTIVE
DELIMITER $$

DROP TRIGGER IF EXISTS trg_books_after_update $$
CREATE TRIGGER trg_books_after_update
AFTER UPDATE ON books
FOR EACH ROW
BEGIN
  IF NEW.available_copies > OLD.available_copies
     AND NEW.available_copies > 0 THEN

    UPDATE reservations
    SET status = 'CLEARED', notification_sent = 0
    WHERE book_id = NEW.book_id AND status = 'ACTIVE'
    ORDER BY reservation_date, reservation_id LIMIT 1;
  END IF;
END$$

DELIMITER ;
