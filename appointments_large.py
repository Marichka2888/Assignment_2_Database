import mysql.connector
from mysql.connector import Error
import random
from datetime import datetime, timedelta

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

def recreate_appointments_table(conn):
    cursor = conn.cursor()
    # Видаляємо стару таблицю, якщо існує
    cursor.execute("DROP TABLE IF EXISTS appointments_large;")
    # Створюємо нову таблицю
    cursor.execute("""
        CREATE TABLE appointments_large (
            appointment_id BIGINT PRIMARY KEY AUTO_INCREMENT,
            client_name VARCHAR(100),
            employee_name VARCHAR(100),
            service_name VARCHAR(100),
            appointment_date DATE,
            status ENUM('Scheduled','Completed','Cancelled'),
            payment_amount DECIMAL(8,2)
        );
    """)
    conn.commit()
    print("Table appointments_large recreated successfully")

def insert_appointments(conn, total=1000000, batch_size=5000):
    cursor = conn.cursor()

    # Отримуємо список клієнтів і сервісів для зв'язку
    cursor.execute("SELECT full_name FROM clients_large;")
    clients = [row[0] for row in cursor.fetchall()]

    cursor.execute("SELECT service_name FROM services_large;")
    services = [row[0] for row in cursor.fetchall()]

    sql = """
        INSERT INTO appointments_large
        (client_name, employee_name, service_name, appointment_date, status, payment_amount)
        VALUES (%s, %s, %s, %s, %s, %s)
    """

    for start in range(0, total, batch_size):
        data = []
        for _ in range(batch_size):
            client = random.choice(clients)
            employee = f"Employee_{random.randint(1, 1000)}"
            service = random.choice(services)
            date = datetime(2024,1,1) + timedelta(days=random.randint(0,364))
            status = random.choices(['Completed','Scheduled','Cancelled'], weights=[0.7,0.2,0.1])[0]
            payment = round(random.uniform(100,1000),2) if status=='Completed' else None
            data.append((client, employee, service, date.strftime("%Y-%m-%d"), status, payment))
        cursor.executemany(sql, data)
        conn.commit()
        print(f"Inserted {start + batch_size} / {total} appointments")

    print("All appointments inserted successfully")

if __name__ == "__main__":
    conn = create_connection()
    if conn:
        recreate_appointments_table(conn)
        insert_appointments(conn, total=1000000, batch_size=5000)
        conn.close()
