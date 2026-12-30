import streamlit as st
from app.database import fetch_all
from app.services.library_service import list_books, add_book

st.title("Book catalogue")
search = st.text_input("Search by title or ISBN")
st.dataframe(list_books(search), use_container_width=True, hide_index=True)

with st.expander("Add a book and its first physical copy"):
    categories = fetch_all("SELECT category_id,category_name FROM categories ORDER BY category_name")
    with st.form("add_book"):
        title = st.text_input("Title *")
        isbn = st.text_input("ISBN")
        category_names = {c['category_name']: c['category_id'] for c in categories}
        category = st.selectbox("Category", ["None"] + list(category_names))
        publisher = st.text_input("Publisher")
        year = st.number_input("Publication year", min_value=0, max_value=2100, value=0)
        accession = st.text_input("Accession number *")
        shelf = st.text_input("Shelf location")
        submitted = st.form_submit_button("Save book")
        if submitted:
            if not title.strip() or not accession.strip():
                st.error("Title and accession number are required.")
            else:
                try:
                    book_id = add_book(title.strip(), isbn.strip(), category_names.get(category), publisher.strip(), year or None, accession.strip(), shelf.strip())
                    st.success(f"Book created successfully (ID {book_id}). Refresh the page to view it.")
                except Exception as exc:
                    st.error(f"Could not save book: {exc}")
