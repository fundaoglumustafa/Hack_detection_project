from contextlib import contextmanager
from typing import Iterator
import pyodbc

from src.config.settings import get_db_settings


@contextmanager
def get_connection() -> Iterator[pyodbc.Connection]:
    settings = get_db_settings()
    conn = pyodbc.connect(settings.build_connection_string(), timeout=5)
    try:
        yield conn
    finally:
        conn.close()


def test_connection() -> tuple[bool, str]:
    try:
        with get_connection() as conn:
            cursor = conn.cursor()
            cursor.execute("SELECT DB_NAME(), @@SERVERNAME;")
            row = cursor.fetchone()
            return True, f"Bağlantı başarılı: {row[0]} ({row[1]})"
    except pyodbc.Error as exc:
        return False, f"Veritabanı bağlantı hatası: {exc}"