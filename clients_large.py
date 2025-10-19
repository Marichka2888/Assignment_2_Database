import mysql.connector
from mysql.connector import Error
import random
import uuid

def create_connection():
    try:
        connection = mysql.connector.connect(
            host="localhost",
            user="root",
            password="MySQL_Student123",
            database="salon_opt"
        )
        if connection.is_connected():
            print("Connection successful")
        return connection
    except Error as e:
        print(f"Error: {e}")
        return None

def create_clients_large_table(conn):
    cursor = conn.cursor()
    cursor.execute("""
        CREATE TABLE IF NOT EXISTS clients_large (
            client_id BIGINT PRIMARY KEY AUTO_INCREMENT,
            full_name VARCHAR(100),
            email VARCHAR(150),
            phone VARCHAR(20),
            registration_date DATE
        );
    """)
    conn.commit()
    print("Table clients_large created")

def insert_large_clients(conn, total=1000000, batch_size=5000):
    cursor = conn.cursor()
    sql = """
        INSERT INTO clients_large
        (full_name, email, phone, registration_date)
        VALUES (%s, %s, %s, %s)
    """

    for start in range(0, total, batch_size):
        data = []
        for _ in range(batch_size):
            name = f"Client_{random.randint(1, 1000000)}"
            email = f"{name.lower()}@example.com"
            phone = f"+380{random.randint(500000000, 999999999)}"
            reg_date = f"202{random.randint(0,4)}-{random.randint(1,12):02}-{random.randint(1,28):02}"
            data.append((name, email, phone, reg_date))
        cursor.executemany(sql, data)
        conn.commit()
        print(f"Inserted {start + batch_size} / {total} clients")

    print("All clients inserted successfully")

if __name__ == "__main__":
    conn = create_connection()
    if conn:
        create_clients_large_table(conn)
        insert_large_clients(conn, total=1000000, batch_size=5000)
        conn.close()
