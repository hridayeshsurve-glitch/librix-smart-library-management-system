import streamlit as st
from app.services.library_service import available_copies, active_members, active_loans, issue_book, return_book

st.title("Book circulation")
left,right = st.columns(2)
with left:
    st.subheader("Issue a book")
    copies = available_copies(); members = active_members()
    if copies and members:
        copy_map = {x['label']:x['copy_id'] for x in copies}
        member_map = {x['label']:x['member_id'] for x in members}
        with st.form("issue_form"):
            copy_label = st.selectbox("Available copy", list(copy_map))
            member_label = st.selectbox("Member", list(member_map))
            days = st.number_input("Loan duration (days)", min_value=1, max_value=90, value=14)
            if st.form_submit_button("Issue book"):
                try:
                    result = issue_book(copy_map[copy_label],member_map[member_label],int(days))
                    st.success(f"Loan created. Due date: {result['due_date'] if result else 'see loan record'}")
                except Exception as exc: st.error(str(exc))
    else:
        st.info("You need at least one available copy and one active member.")
with right:
    st.subheader("Return a book")
    loans = active_loans()
    if loans:
        loan_map = {x['label']:x['loan_id'] for x in loans}
        with st.form("return_form"):
            loan_label = st.selectbox("Active loan", list(loan_map))
            condition = st.selectbox("Copy condition", ["GOOD","DAMAGED","LOST"])
            if st.form_submit_button("Process return"):
                try:
                    result = return_book(loan_map[loan_label],condition)
                    st.success(f"Return processed. Overdue days: {result['overdue_days']}; fine: ₹{result['fine_amount']}")
                except Exception as exc: st.error(str(exc))
    else: st.info("There are no active loans.")
