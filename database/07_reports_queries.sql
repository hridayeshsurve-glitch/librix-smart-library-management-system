USE librix_db;

-- 1. Available book copies
SELECT * FROM vw_available_books ORDER BY title;

-- 2. Overdue active loans
SELECT * FROM vw_active_loans WHERE overdue_days>0 ORDER BY overdue_days DESC;

-- 3. Fine calculation preview (₹5/day default demonstration policy)
SELECT l.loan_id,m.full_name,b.title,l.due_date,
       GREATEST(DATEDIFF(CURRENT_DATE,l.due_date),0) AS overdue_days,
       GREATEST(DATEDIFF(CURRENT_DATE,l.due_date),0)*5.00 AS estimated_fine
FROM loans l JOIN members m ON m.member_id=l.member_id
JOIN book_copies bc ON bc.copy_id=l.copy_id JOIN books b ON b.book_id=bc.book_id
WHERE l.loan_status='ACTIVE';

-- 4. Most-borrowed books
SELECT * FROM vw_popular_books ORDER BY times_borrowed DESC,title LIMIT 10;

-- 5. Monthly borrowing trend
SELECT * FROM vw_monthly_borrowing ORDER BY borrowing_month;

-- 6. Member borrowing history
SELECT m.full_name,b.title,l.issue_date,l.due_date,l.loan_status
FROM loans l JOIN members m ON m.member_id=l.member_id
JOIN book_copies bc ON bc.copy_id=l.copy_id JOIN books b ON b.book_id=bc.book_id
ORDER BY l.issue_date DESC;

-- 7. Fine collection summary
SELECT fine_status,COUNT(*) AS fine_count,SUM(fine_amount) AS assessed_amount
FROM fines GROUP BY fine_status;

-- 8. Members with the highest borrowing count
SELECT m.member_id,m.full_name,COUNT(l.loan_id) AS borrowing_count
FROM members m LEFT JOIN loans l ON l.member_id=m.member_id
GROUP BY m.member_id,m.full_name ORDER BY borrowing_count DESC;
