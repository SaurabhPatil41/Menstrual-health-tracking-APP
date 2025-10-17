# test_connection.py
from database import connect_db

try:
    connection = connect_db()
    if connection.is_connected():
        print("Connected to MySQL database successfully")
except Exception as e:
    print(f"Error: {e}")
finally:
    if connection.is_connected():
        connection.close()
        print("MySQL connection is closed")
