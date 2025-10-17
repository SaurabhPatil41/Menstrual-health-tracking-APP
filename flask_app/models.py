# models.py
from database import connect_db
import hashlib

def create_user(username, email, password):
    db = connect_db()
    cursor = db.cursor()
    # Hash the password for security
    hashed_password = hashlib.sha256(password.encode()).hexdigest()
    
    query = "INSERT INTO users (username, email, password) VALUES (%s, %s, %s)"
    values = (username, email, hashed_password)
    
    try:
        cursor.execute(query, values)
        db.commit()
        return True
    except mysql.connector.Error as err:
        print(f"Error: {err}")
        return False
    finally:
        cursor.close()
        db.close()

def verify_user(email, password):
    db = connect_db()
    cursor = db.cursor(dictionary=True)
    
    query = "SELECT * FROM users WHERE email = %s"
    cursor.execute(query, (email,))
    user = cursor.fetchone()
    
    if user:
        # Check the password hash
        hashed_password = hashlib.sha256(password.encode()).hexdigest()
        if user['password'] == hashed_password:
            return user
    return None
