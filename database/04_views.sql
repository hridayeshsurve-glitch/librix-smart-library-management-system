USE librix_db;

CREATE OR REPLACE VIEW vw_book_inventory AS
SELECT b.book_id,b.title,b.isbn,c.category_name,
       COUNT(bc.copy_id) AS total_copies,
       SUM(bc.copy_status='AVAILABLE') AS available_copies,
       SUM(bc.copy_status='ISSUED') AS issued_copies,
       SUM(bc.copy_status='LOST') AS lost_copies
FROM books b
LEFT JOIN categories c ON c.category_id=b.category_id
LEFT JOIN book_copies bc ON bc.book_id=b.book_id
GROUP BY b.book_id,b.title,b.isbn,c.category_name;

CREATE OR REPLACE VIEW vw_available_books AS
SELECT b.book_id,b.title,b.isbn,c.category_name,bc.copy_id,bc.accession_number,bc.shelf_location
FROM books b
JOIN book_copies bc ON bc.book_id=b.book_id
LEFT JOIN categories c ON c.category_id=b.category_id
WHERE bc.copy_status='AVAILABLE';

CREATE OR REPLACE VIEW vw_active_loans AS
SELECT l.loan_id,m.member_id,m.enrollment_no,m.full_name,b.title,
       bc.accession_number,l.issue_date,l.due_date,
       GREATEST(DATEDIFF(CURRENT_DATE,l.due_date),0) AS overdue_days,
       CASE WHEN l.due_date<CURRENT_DATE THEN 'OVERDUE' ELSE 'ON TIME' END AS loan_health
FROM loans l
JOIN members m ON m.member_id=l.member_id
JOIN book_copies bc ON bc.copy_id=l.copy_id
JOIN books b ON b.book_id=bc.book_id
WHERE l.loan_status='ACTIVE';

CREATE OR REPLACE VIEW vw_fine_summary AS
SELECT f.fine_id,f.loan_id,m.full_name,b.title,f.overdue_days,f.fine_amount,
       COALESCE(SUM(fp.amount_paid),0) AS amount_paid,
       GREATEST(f.fine_amount-COALESCE(SUM(fp.amount_paid),0),0) AS balance_due,
       f.fine_status
FROM fines f
JOIN loans l ON l.loan_id=f.loan_id
JOIN members m ON m.member_id=l.member_id
JOIN book_copies bc ON bc.copy_id=l.copy_id
JOIN books b ON b.book_id=bc.book_id
LEFT JOIN fine_payments fp ON fp.fine_id=f.fine_id
GROUP BY f.fine_id,f.loan_id,m.full_name,b.title,f.overdue_days,f.fine_amount,f.fine_status;

CREATE OR REPLACE VIEW vw_monthly_borrowing AS
SELECT DATE_FORMAT(issue_date,'%Y-%m') AS borrowing_month,COUNT(*) AS loans_issued
FROM loans GROUP BY DATE_FORMAT(issue_date,'%Y-%m');

CREATE OR REPLACE VIEW vw_popular_books AS
SELECT b.book_id,b.title,COUNT(l.loan_id) AS times_borrowed
FROM books b
LEFT JOIN book_copies bc ON bc.book_id=b.book_id
LEFT JOIN loans l ON l.copy_id=bc.copy_id
GROUP BY b.book_id,b.title;
