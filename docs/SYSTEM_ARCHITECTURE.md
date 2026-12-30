# System architecture

## Logical layers

1. Presentation: Streamlit pages for dashboard, catalogue, members, circulation and fines.
2. Service: Python functions implementing application workflows.
3. Data access: MySQL Connector/Python and parameterized statements.
4. Database: normalized tables, constraints, views, triggers and stored procedures.
5. Analytics: Power BI reads reporting views for operational and management insights.

## Data flow: issue a book

1. Librarian selects an available physical copy and active member.
2. Streamlit calls the Python service.
3. Python calls `sp_issue_book`.
4. `trg_loans_before_insert` validates copy and member state.
5. Loan row is inserted; `trg_loans_after_insert` changes the copy state to `ISSUED`.
6. Dashboard views reflect the new active loan.

## Data flow: return a book

1. Librarian selects an active loan and records the copy condition.
2. Python calls `sp_return_book`.
3. Procedure calculates overdue days and applicable daily fine rate.
4. Return trigger closes the loan and updates the physical copy status.
5. Procedure creates a fine record if the loan is overdue.
6. Fine payments can be recorded in one or more transactions.

## Security boundaries

Credentials are supplied through environment variables. User-entered values use parameterized queries. A production deployment must add authentication, authorization checks on every protected operation, least-privilege database accounts, TLS, audit event capture, backups and tested recovery procedures.
