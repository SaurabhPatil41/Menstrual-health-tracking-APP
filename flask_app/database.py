# database.py
import mysql.connector

def connect_db():
    return mysql.connector.connect(
        host="localhost",
        user="root",
        password="saurabh47#",
        database="menstrual_cycle_app"
    )
