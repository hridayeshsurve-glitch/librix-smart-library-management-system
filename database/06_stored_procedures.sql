USE librix_db;
DELIMITER $$

DROP PROCEDURE IF EXISTS sp_issue_book$$
CREATE PROCEDURE sp_issue_book(
  IN p_copy_id INT UNSIGNED,
  IN p_member_id INT UNSIGNED,
  IN p_issued_by INT UNSIGNED,
  IN p_loan_days INT UNSIGNED
)
BEGIN
  DECLARE v_due DATE;
  IF p_loan_days=0 OR p_loan_days>90 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Loan period must be between 1 and 90 days';
  END IF;
  SET v_due=DATE_ADD(CURRENT_DATE,INTERVAL p_loan_days DAY);
  INSERT INTO loans(copy_id,member_id,issued_by,issue_date,due_date)
  VALUES(p_copy_id,p_member_id,p_issued_by,CURRENT_DATE,v_due);
  SELECT LAST_INSERT_ID() AS loan_id,v_due AS due_date;
END$$

DROP PROCEDURE IF EXISTS sp_return_book$$
CREATE PROCEDURE sp_return_book(
  IN p_loan_id BIGINT UNSIGNED,
  IN p_received_by INT UNSIGNED,
  IN p_condition VARCHAR(10)
)
BEGIN
  DECLARE v_due DATE;
  DECLARE v_return DATE;
  DECLARE v_days INT UNSIGNED DEFAULT 0;
  DECLARE v_rate DECIMAL(8,2) DEFAULT 0;
  DECLARE v_policy_id INT UNSIGNED;
  DECLARE v_loan_status VARCHAR(20);
  DECLARE v_fine DECIMAL(10,2) DEFAULT 0;

  SELECT due_date,loan_status INTO v_due,v_loan_status
  FROM loans WHERE loan_id=p_loan_id FOR UPDATE;
  IF v_loan_status IS NULL OR v_loan_status <> 'ACTIVE' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Loan not found or already closed';
  END IF;
  SET v_return=CURRENT_DATE;
  SET v_days=GREATEST(DATEDIFF(v_return,v_due),0);

  IF v_days>0 THEN
    SELECT policy_id,daily_rate INTO v_policy_id,v_rate
    FROM fine_policies
    WHERE is_active=TRUE AND effective_from<=v_return
      AND (effective_to IS NULL OR effective_to>=v_return)
    ORDER BY effective_from DESC LIMIT 1;
    SET v_fine=v_days*COALESCE(v_rate,5.00);
  END IF;

  INSERT INTO returns(loan_id,received_by,return_date,condition_on_return)
  VALUES(p_loan_id,p_received_by,v_return,p_condition);

  IF v_fine>0 THEN
    INSERT INTO fines(loan_id,policy_id,overdue_days,fine_amount)
    VALUES(p_loan_id,v_policy_id,v_days,v_fine);
  END IF;
  SELECT p_loan_id AS loan_id,v_days AS overdue_days,v_fine AS fine_amount;
END$$

DROP PROCEDURE IF EXISTS sp_record_fine_payment$$
CREATE PROCEDURE sp_record_fine_payment(
  IN p_fine_id BIGINT UNSIGNED,
  IN p_amount DECIMAL(10,2),
  IN p_method VARCHAR(10),
  IN p_received_by INT UNSIGNED,
  IN p_reference VARCHAR(100)
)
BEGIN
  DECLARE v_total DECIMAL(10,2);
  DECLARE v_paid DECIMAL(10,2);
  SELECT fine_amount INTO v_total FROM fines WHERE fine_id=p_fine_id FOR UPDATE;
  IF v_total IS NULL THEN SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Fine not found'; END IF;
  SELECT COALESCE(SUM(amount_paid),0) INTO v_paid FROM fine_payments WHERE fine_id=p_fine_id;
  IF p_amount<=0 OR v_paid+p_amount>v_total THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Payment must be positive and cannot exceed outstanding balance';
  END IF;
  INSERT INTO fine_payments(fine_id,received_by,amount_paid,payment_method,reference_code)
  VALUES(p_fine_id,p_received_by,p_amount,p_method,p_reference);
  SELECT p_fine_id AS fine_id,(v_total-v_paid-p_amount) AS remaining_balance;
END$$
DELIMITER ;
