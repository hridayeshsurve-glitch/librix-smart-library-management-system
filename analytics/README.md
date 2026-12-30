# Power BI integration guide

## Connect Power BI Desktop to MySQL

1. Install the MySQL Connector/NET or the MySQL driver required by your Power BI Desktop version.
2. Open Power BI Desktop → **Get data** → **MySQL database**.
3. Server: `localhost:3306` (adjust to your server).
4. Database: `librix_db`.
5. Select Import for the first student demo. DirectQuery support depends on connector and driver configuration.
6. Select these views: `vw_book_inventory`, `vw_available_books`, `vw_active_loans`, `vw_fine_summary`, `vw_monthly_borrowing`, `vw_popular_books`.

Never embed database passwords in the PBIX or publish credentials in GitHub. Configure credentials in Power BI's data-source settings. A gateway is needed for scheduled refresh against a local/on-premises MySQL server after publishing to Power BI Service.

## Suggested report pages

### 1. Library overview
- Card: total titles
- Card: total physical copies
- Card: available copies
- Card: active loans
- Card: overdue loans
- Donut: copy status distribution

### 2. Circulation analytics
- Line chart: monthly loans issued
- Bar chart: top 10 borrowed titles
- Table: active and overdue loans
- Slicers: category, member type, date

### 3. Fine analytics
- Card: total assessed fines
- Card: total collected payments
- Card: outstanding balance
- Column chart: fine amount by month (use payment date or assessed date based on the question)
- Table: fine status and member

## Example DAX measures

Create measures after loading the relevant tables/views. Adjust table names if Power BI renames them.

```DAX
Total Titles = DISTINCTCOUNT(books[book_id])
Total Copies = COUNTROWS(book_copies)
Available Copies = CALCULATE(COUNTROWS(book_copies), book_copies[copy_status] = "AVAILABLE")
Active Loans = CALCULATE(COUNTROWS(loans), loans[loan_status] = "ACTIVE")
Overdue Loans = CALCULATE(COUNTROWS(vw_active_loans), vw_active_loans[overdue_days] > 0)
Fines Assessed = SUM(fines[fine_amount])
Fines Collected = SUM(fine_payments[amount_paid])
Outstanding Fines = [Fines Assessed] - [Fines Collected]
Availability % = DIVIDE([Available Copies], [Total Copies], 0)
```

## Model relationships

If importing base tables, create relationships on their primary/foreign keys. Use single-direction filtering unless a specific analytical need requires otherwise. Avoid relating the same entity redundantly through both base tables and views. For a simpler first report, load the six reporting views and build visuals directly from them.

## Important

The `.pbix` file is created and saved from Power BI Desktop. This repository contains the dashboard specification and measures; add your actual `.pbix` and screenshots after you build and verify the report locally.
