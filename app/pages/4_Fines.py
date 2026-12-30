import streamlit as st
from app.database import fetch_all, db_cursor

st.title("Fine management")
st.dataframe(fetch_all("SELECT * FROM vw_fine_summary ORDER BY fine_id DESC"),use_container_width=True,hide_index=True)
fines=fetch_all("SELECT fine_id,CONCAT('Fine #',fine_id,' — balance ₹',balance_due) label,balance_due FROM vw_fine_summary WHERE balance_due>0 ORDER BY fine_id")
if fines:
    st.subheader("Record payment")
    mapping={f['label']:f for f in fines}
    with st.form("payment"):
        label=st.selectbox("Outstanding fine",list(mapping))
        f=mapping[label]
        amount=st.number_input("Amount received (₹)",min_value=0.01,max_value=float(f['balance_due']),value=float(f['balance_due']))
        method=st.selectbox("Payment method",["CASH","UPI","CARD","OTHER"])
        reference=st.text_input("Reference code (optional)")
        if st.form_submit_button("Record payment"):
            try:
                with db_cursor() as (_,cur):
                    cur.callproc("sp_record_fine_payment",(f['fine_id'],amount,method,None,reference or None))
                st.success("Payment recorded.")
            except Exception as exc: st.error(str(exc))
else:
    st.success("No outstanding fines.")
