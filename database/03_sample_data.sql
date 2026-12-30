USE librix_db;

INSERT INTO categories (category_name, description) VALUES
('Technology','Computing, engineering and emerging technology'),
('Fiction','Novels and literary fiction'),
('Biography','Life stories and memoirs'),
('Science','Natural and applied sciences'),
('Business','Management, economics and entrepreneurship')
ON DUPLICATE KEY UPDATE description=VALUES(description);

INSERT INTO authors (author_name)
SELECT x.author_name FROM (
  SELECT 'A.P.J. Abdul Kalam' author_name UNION ALL
  SELECT 'George Orwell' UNION ALL SELECT 'R.K. Narayan' UNION ALL
  SELECT 'Paulo Coelho' UNION ALL SELECT 'James Clear' UNION ALL
  SELECT 'Andrew S. Tanenbaum'
) x
WHERE NOT EXISTS (SELECT 1 FROM authors a WHERE a.author_name=x.author_name);

INSERT INTO books (isbn,title,category_id,publisher,publication_year,language) VALUES
('9788173711466','Wings of Fire',(SELECT category_id FROM categories WHERE category_name='Biography'),'Universities Press',1999,'English'),
('9780141036144','Animal Farm',(SELECT category_id FROM categories WHERE category_name='Fiction'),'Penguin',1945,'English'),
('9788185986173','Malgudi Days',(SELECT category_id FROM categories WHERE category_name='Fiction'),'Indian Thought',1943,'English'),
('9780061122415','The Alchemist',(SELECT category_id FROM categories WHERE category_name='Fiction'),'HarperOne',1988,'English'),
('9780735211292','Atomic Habits',(SELECT category_id FROM categories WHERE category_name='Business'),'Avery',2018,'English'),
('9780132126953','Computer Networks',(SELECT category_id FROM categories WHERE category_name='Technology'),'Pearson',2010,'English')
ON DUPLICATE KEY UPDATE title=VALUES(title);

INSERT INTO book_authors (book_id,author_id)
SELECT b.book_id,a.author_id FROM books b JOIN authors a ON
 (b.title='Wings of Fire' AND a.author_name='A.P.J. Abdul Kalam') OR
 (b.title='Animal Farm' AND a.author_name='George Orwell') OR
 (b.title='Malgudi Days' AND a.author_name='R.K. Narayan') OR
 (b.title='The Alchemist' AND a.author_name='Paulo Coelho') OR
 (b.title='Atomic Habits' AND a.author_name='James Clear') OR
 (b.title='Computer Networks' AND a.author_name='Andrew S. Tanenbaum')
WHERE NOT EXISTS (SELECT 1 FROM book_authors ba WHERE ba.book_id=b.book_id AND ba.author_id=a.author_id);

INSERT INTO book_copies (book_id,accession_number,shelf_location,copy_status,acquired_on)
SELECT b.book_id, x.accession, x.shelf, 'AVAILABLE', CURRENT_DATE
FROM books b JOIN (
 SELECT '9788173711466' isbn,'LIB-0001' accession,'A1-01' shelf UNION ALL
 SELECT '9788173711466','LIB-0002','A1-01' UNION ALL
 SELECT '9780141036144','LIB-0003','B1-02' UNION ALL
 SELECT '9788185986173','LIB-0004','B1-03' UNION ALL
 SELECT '9780061122415','LIB-0005','B1-04' UNION ALL
 SELECT '9780735211292','LIB-0006','C1-01' UNION ALL
 SELECT '9780132126953','LIB-0007','T1-01'
) x ON x.isbn=b.isbn
ON DUPLICATE KEY UPDATE accession_number=VALUES(accession_number);

INSERT INTO members (enrollment_no,full_name,email,department,member_type) VALUES
('LIB-STU-001','Aarav Shah','aarav.shah@example.edu','Computer Science','STUDENT'),
('LIB-STU-002','Diya Patel','diya.patel@example.edu','Computer Science','STUDENT'),
('LIB-STU-003','Kabir Singh','kabir.singh@example.edu','Cybersecurity','STUDENT'),
('LIB-FAC-001','Mira Rao','mira.rao@example.edu','Computer Science','FACULTY')
ON DUPLICATE KEY UPDATE full_name=VALUES(full_name);

INSERT INTO fine_policies (policy_name,daily_rate,effective_from,is_active)
SELECT 'Standard overdue rate',5.00,'2025-01-01',TRUE
WHERE NOT EXISTS (SELECT 1 FROM fine_policies WHERE policy_name='Standard overdue rate');

-- Demo data uses valid historical loans; triggers are installed separately.
INSERT INTO loans (copy_id,member_id,issue_date,due_date,loan_status)
SELECT c.copy_id,m.member_id,DATE_SUB(CURRENT_DATE,INTERVAL 12 DAY),DATE_SUB(CURRENT_DATE,INTERVAL 5 DAY),'ACTIVE'
FROM book_copies c JOIN books b ON b.book_id=c.book_id JOIN members m ON m.enrollment_no='LIB-STU-001'
WHERE b.title='Animal Farm' AND c.accession_number='LIB-0003'
AND NOT EXISTS (SELECT 1 FROM loans l WHERE l.copy_id=c.copy_id AND l.loan_status='ACTIVE');
UPDATE book_copies SET copy_status='ISSUED' WHERE accession_number='LIB-0003'
AND EXISTS (SELECT 1 FROM loans l WHERE l.copy_id=book_copies.copy_id AND l.loan_status='ACTIVE');
