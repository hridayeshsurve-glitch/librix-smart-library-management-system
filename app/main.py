import streamlit as st
from mysql.connector import Error
from app.database import fetch_all
from app.services.library_service import dashboard_metrics

st.set_page_config(page_title="LIBRIX | Smart Library", page_icon="📚", layout="wide")
st.title("📚 LIBRIX")
st.caption("Smart Library Management & Analytics System")

try:
    m = dashboard_metrics()
    cols = st.columns(4)
    for col, label, key in zip(cols,
        ["Book titles", "Physical copies", "Available copies", "Active loans"],
        ["titles", "copies", "available", "active_loans"]):
        col.metric(label, m[key])
    cols = st.columns(3)
    cols[0].metric("Overdue loans", m["overdue"])
    cols[1].metric("Fines assessed", f"₹{float(m['fines_assessed']):,.2f}")
    cols[2].metric("Fines collected", f"₹{float(m['fines_collected']):,.2f}")

    st.subheader("Currently active loans")
    st.dataframe(fetch_all("SELECT * FROM vw_active_loans ORDER BY due_date"), use_container_width=True, hide_index=True)
    st.subheader("Most borrowed books")
    st.dataframe(fetch_all("SELECT * FROM vw_popular_books ORDER BY times_borrowed DESC LIMIT 10"), use_container_width=True, hide_index=True)
except Error as exc:
    st.error("Could not connect to MySQL. Check your .env settings and confirm that the SQL scripts have been executed.")
    st.code(str(exc))

st.info("Use the pages in the sidebar for book catalogue, members and circulation. Power BI reporting is documented in analytics/README.md.")
