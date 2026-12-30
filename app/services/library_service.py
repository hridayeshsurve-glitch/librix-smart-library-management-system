"""Application service layer for core library operations."""
from app.database import db_cursor, fetch_all, fetch_one


def dashboard_metrics():
    return fetch_one("""
        SELECT
          (SELECT COUNT(*) FROM books) AS titles,
          (SELECT COUNT(*) FROM book_copies) AS copies,
          (SELECT COUNT(*) FROM book_copies WHERE copy_status='AVAILABLE') AS available,
          (SELECT COUNT(*) FROM loans WHERE loan_status='ACTIVE') AS active_loans,
          (SELECT COUNT(*) FROM loans WHERE loan_status='ACTIVE' AND due_date<CURRENT_DATE) AS overdue,
          (SELECT COALESCE(SUM(fine_amount),0) FROM fines) AS fines_assessed,
          (SELECT COALESCE(SUM(amount_paid),0) FROM fine_payments) AS fines_collected
    """)


def list_books(search=""):
    return fetch_all("""
      SELECT b.book_id,b.title,b.isbn,COALESCE(c.category_name,'Uncategorised') category,
             COALESCE(GROUP_CONCAT(DISTINCT a.author_name ORDER BY a.author_name SEPARATOR ', '),'—') authors,
             COALESCE(inv.total_copies,0) total_copies,COALESCE(inv.available_copies,0) available_copies
      FROM books b LEFT JOIN categories c ON c.category_id=b.category_id
      LEFT JOIN book_authors ba ON ba.book_id=b.book_id LEFT JOIN authors a ON a.author_id=ba.author_id
      LEFT JOIN vw_book_inventory inv ON inv.book_id=b.book_id
      WHERE b.title LIKE %s OR COALESCE(b.isbn,'') LIKE %s
      GROUP BY b.book_id,b.title,b.isbn,c.category_name,inv.total_copies,inv.available_copies
      ORDER BY b.title
    """, (f"%{search}%", f"%{search}%"))


def list_members(search=""):
    return fetch_all("""SELECT member_id,enrollment_no,full_name,email,department,member_status
      FROM members WHERE full_name LIKE %s OR enrollment_no LIKE %s ORDER BY full_name""",
      (f"%{search}%", f"%{search}%"))


def add_book(title, isbn, category_id, publisher, year, accession_number, shelf):
    with db_cursor() as (_, cur):
        cur.execute("INSERT INTO books(title,isbn,category_id,publisher,publication_year) VALUES(%s,%s,%s,%s,%s)",
                    (title, isbn or None, category_id or None, publisher or None, year or None))
        book_id = cur.lastrowid
        cur.execute("INSERT INTO book_copies(book_id,accession_number,shelf_location) VALUES(%s,%s,%s)",
                    (book_id, accession_number, shelf or None))
        return book_id


def issue_book(copy_id, member_id, loan_days):
    with db_cursor() as (_, cur):
        cur.callproc("sp_issue_book", (copy_id, member_id, None, loan_days))
        result = None
        for result_set in cur.stored_results():
            result = result_set.fetchone()
        return result


def return_book(loan_id, condition="GOOD"):
    with db_cursor() as (_, cur):
        cur.callproc("sp_return_book", (loan_id, None, condition))
        result = None
        for result_set in cur.stored_results():
            result = result_set.fetchone()
        return result


def available_copies():
    return fetch_all("""SELECT copy_id,CONCAT(title,' — ',accession_number) label
      FROM vw_available_books ORDER BY title,accession_number""")


def active_members():
    return fetch_all("SELECT member_id,CONCAT(full_name,' (',enrollment_no,')') label FROM members WHERE member_status='ACTIVE' ORDER BY full_name")


def active_loans():
    return fetch_all("SELECT loan_id,CONCAT(full_name,' — ',title,' — due ',due_date) label FROM vw_active_loans ORDER BY due_date")
