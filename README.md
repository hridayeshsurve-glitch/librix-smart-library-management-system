# LIBRIX — Smart Library Management System

LIBRIX is a database-driven library management and analytics project built with **MySQL 8.0+, Python, Streamlit and Power BI**. It demonstrates relational database design, book-copy inventory, circulation workflows, overdue tracking, fine management, reporting views and a modular application layer.

> Academic project / demonstration software. Use synthetic member data only. It is not production-ready until the deployment and security checklist below has been completed.

## Features

- Normalized relational schema with 14 tables.
- Book titles, authors, categories and individually tracked physical copies.
- Member registration and member status management.
- Issue and return workflows using stored procedures and triggers.
- Availability and active-loan reporting views.
- Overdue-day and fine assessment workflow.
- Partial fine payments and payment status tracking.
- Streamlit dashboard, catalogue, member, circulation and fine pages.
- Power BI integration guide with suggested KPIs and DAX measures.
- Automated tests for fine calculation logic.

## Architecture

```text
Streamlit UI  --->  Python service layer  --->  MySQL 8 database
                                               |-- Tables / constraints
                                               |-- Views
                                               |-- Triggers
                                               |-- Stored procedures

Power BI Desktop  ----------------------------> MySQL reporting views
```

## Repository structure

```text
 database/       Ordered SQL setup, schema, seed data, views, triggers,
                 stored procedures and report queries
 app/            Streamlit application, connection layer and services
 analytics/      Power BI connection and dashboard guide
 docs/           Architecture and database design notes
 tests/          Automated tests
```

## Setup

### 1. Create the database

Open MySQL Workbench and execute the SQL files in this order:

1. `database/01_database_setup.sql`
2. `database/02_table_creation.sql`
3. `database/03_sample_data.sql`
4. `database/04_views.sql`
5. `database/05_triggers.sql`
6. `database/06_stored_procedures.sql`

Then run `database/07_reports_queries.sql` to inspect the reporting outputs.

### 2. Configure Python

Python 3.10+ is recommended.

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
pip install -r requirements.txt
Copy-Item .env.example .env
```

Edit `.env` with your local MySQL connection details. Do not commit `.env`.

### 3. Run the application

From the repository root:

```powershell
streamlit run app/main.py
```

The application pages appear in the Streamlit sidebar.

## Default demo data

The seed script creates sample books, authors, copies, members and one active loan. All names and email addresses are fictional examples. Replace them with synthetic records for your demonstration; do not use real student personal information in a public repository.

## Power BI

Follow `analytics/README.md` to connect Power BI Desktop to the `librix_db` MySQL database and build visuals from the reporting views.

## Security notes

- Database credentials are loaded from `.env`; only `.env.example` belongs in Git.
- The Python database layer uses parameterized SQL for user-provided values.
- Password hashes are stored in the schema; account provisioning and login UI are not yet implemented in this starter release.
- Configure a dedicated least-privilege MySQL account before any shared deployment. Do not run a public app using the MySQL root account.
- Audit log schema is provided; application-wide audit event capture is a planned enhancement.
- Use HTTPS and proper secret management for any hosted deployment.

## Known limitations / next development tasks

- Authentication and role-based authorization are not yet wired into the Streamlit interface.
- Reservation queue workflow is represented in the schema but its UI and procedures are pending.
- The current fine policy uses the active daily rate for the return date; progressive tiered fine policies are not implemented.
- Power BI `.pbix` must be authored and saved using Power BI Desktop; the repository includes connection and report specifications, not a generated PBIX file.
- Add integration tests against a disposable MySQL database before treating this as production software.

## Academic demonstration checklist

1. Explain 1NF, 2NF and 3NF with examples from the schema.
2. Demonstrate one-to-many and many-to-many relationships.
3. Issue a copy and show its status changing to `ISSUED`.
4. Return an overdue loan and show the fine calculation.
5. Record a partial fine payment and show its remaining balance.
6. Query the views for available books, overdue loans and popular books.
7. Show Power BI KPIs and borrowing trends.

## License

Educational use. Add a license file if you choose a specific open-source license for redistribution.
