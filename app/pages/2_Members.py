import streamlit as st
from app.database import fetch_all
from app.services.library_service import list_members

st.title("Members")
search = st.text_input("Search members")
st.dataframe(list_members(search), use_container_width=True, hide_index=True)

with st.expander("Register a member"):
    with st.form("register_member"):
        enrollment = st.text_input("Enrollment number *")
        name = st.text_input("Full name *")
        email = st.text_input("Email *")
        phone = st.text_input("Phone")
        department = st.text_input("Department")
        member_type = st.selectbox("Member type", ["STUDENT", "FACULTY", "STAFF", "OTHER"])
        if st.form_submit_button("Register"):
            if not all(x.strip() for x in [enrollment,name,email]):
                st.error("Enrollment number, name and email are required.")
            else:
                try:
                    with __import__('app.database',fromlist=['db_cursor']).db_cursor() as (_,cur):
                        cur.execute("INSERT INTO members(enrollment_no,full_name,email,phone,department,member_type) VALUES(%s,%s,%s,%s,%s,%s)",
                                    (enrollment,name,email,phone,department,member_type))
                    st.success("Member registered. Refresh to see the record.")
                except Exception as exc:
                    st.error(f"Registration failed: {exc}")
