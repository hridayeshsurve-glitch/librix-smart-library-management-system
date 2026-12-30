USE librix_db;
DELIMITER $$

DROP TRIGGER IF EXISTS trg_loans_before_insert$$
CREATE TRIGGER trg_loans_before_insert
BEFORE INSERT ON loans FOR EACH ROW
BEGIN
  DECLARE v_copy_status VARCHAR(20);
  DECLARE v_member_status VARCHAR(20);
  SELECT copy_status INTO v_copy_status FROM book_copies WHERE copy_id=NEW.copy_id FOR UPDATE;
  SELECT member_status INTO v_member_status FROM members WHERE member_id=NEW.member_id;
  IF v_copy_status IS NULL OR v_copy_status <> 'AVAILABLE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Selected book copy is not available';
  END IF;
  IF v_member_status IS NULL OR v_member_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Member is not active';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_loans_after_insert$$
CREATE TRIGGER trg_loans_after_insert
AFTER INSERT ON loans FOR EACH ROW
BEGIN
  UPDATE book_copies SET copy_status='ISSUED' WHERE copy_id=NEW.copy_id;
END$$

DROP TRIGGER IF EXISTS trg_returns_before_insert$$
CREATE TRIGGER trg_returns_before_insert
BEFORE INSERT ON returns FOR EACH ROW
BEGIN
  DECLARE v_status VARCHAR(20);
  SELECT loan_status INTO v_status FROM loans WHERE loan_id=NEW.loan_id FOR UPDATE;
  IF v_status IS NULL OR v_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Loan is not active or has already been returned';
  END IF;
END$$

DROP TRIGGER IF EXISTS trg_returns_after_insert$$
CREATE TRIGGER trg_returns_after_insert
AFTER INSERT ON returns FOR EACH ROW
BEGIN
  DECLARE v_copy_id INT UNSIGNED;
  SELECT copy_id INTO v_copy_id FROM loans WHERE loan_id=NEW.loan_id;
  UPDATE loans SET loan_status=IF(NEW.condition_on_return='LOST','LOST','RETURNED') WHERE loan_id=NEW.loan_id;
  UPDATE book_copies SET copy_status=CASE
    WHEN NEW.condition_on_return='LOST' THEN 'LOST'
    WHEN NEW.condition_on_return='DAMAGED' THEN 'DAMAGED'
    ELSE 'AVAILABLE' END
  WHERE copy_id=v_copy_id;
END$$

DROP TRIGGER IF EXISTS trg_fine_payment_after_insert$$
CREATE TRIGGER trg_fine_payment_after_insert
AFTER INSERT ON fine_payments FOR EACH ROW
BEGIN
  DECLARE v_total DECIMAL(10,2);
  DECLARE v_paid DECIMAL(10,2);
  SELECT fine_amount INTO v_total FROM fines WHERE fine_id=NEW.fine_id;
  SELECT COALESCE(SUM(amount_paid),0) INTO v_paid FROM fine_payments WHERE fine_id=NEW.fine_id;
  IF v_paid >= v_total THEN
    UPDATE fines SET fine_status='PAID' WHERE fine_id=NEW.fine_id;
  ELSE
    UPDATE fines SET fine_status='PARTIALLY_PAID' WHERE fine_id=NEW.fine_id;
  END IF;
END$$
DELIMITER ;
