"""MySQL connection helpers. Credentials are read from environment variables."""
from contextlib import contextmanager
import mysql.connector
from mysql.connector import Error
from app.config import DB_CONFIG


def get_connection():
    return mysql.connector.connect(**DB_CONFIG)


@contextmanager
def db_cursor(dictionary=True):
    conn = get_connection()
    cursor = conn.cursor(dictionary=dictionary)
    try:
        yield conn, cursor
        conn.commit()
    except Exception:
        conn.rollback()
        raise
    finally:
        cursor.close()
        conn.close()


def fetch_all(query, params=None):
    with db_cursor() as (_, cursor):
        cursor.execute(query, params or ())
        return cursor.fetchall()


def fetch_one(query, params=None):
    with db_cursor() as (_, cursor):
        cursor.execute(query, params or ())
        return cursor.fetchone()
