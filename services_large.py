clients = [f"Client_{i}" for i in range(1, 1000001)]
services = [
    "Service_49","Service_40","Service_32","Service_27","Service_17",
    "Service_37","Service_12","Service_3","Service_44","Service_48",
    "Service_2","Service_34","Service_42","Service_13","Service_35",
    "Service_24","Service_4","Service_7","Service_22","Service_38",
    "Service_26","Service_20","Service_6","Service_28","Service_8",
    "Service_25","Service_15","Service_45","Service_14","Service_30",
    "Service_11","Service_43","Service_19","Service_21","Service_39",
    "Service_46","Service_1","Service_31","Service_41","Service_10",
    "Service_9","Service_16","Service_18","Service_29","Service_50",
    "Service_36","Service_23","Service_47","Service_5","Service_33"
]

import mysql.connector
from mysql.connector import Error
import random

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


def insert_large_services(conn, total=1000000, batch_size=5000):
    cursor = conn.cursor()

    # ✅ очищаємо таблицю перед вставкою
    cursor.execute("TRUNCATE TABLE services_large;")
    conn.commit()
    print("Table services_large cleared")

    sql = """
        INSERT INTO services_large
        (service_name, category, price)
        VALUES (%s, %s, %s)
    """

    service_names = [
        "Service_49","Service_40","Service_32","Service_27","Service_17",
        "Service_37","Service_12","Service_3","Service_44","Service_48",
        "Service_2","Service_34","Service_42","Service_13","Service_35",
        "Service_24","Service_4","Service_7","Service_22","Service_38",
        "Service_26","Service_20","Service_6","Service_28","Service_8",
        "Service_25","Service_15","Service_45","Service_14","Service_30",
        "Service_11","Service_43","Service_19","Service_21","Service_39",
        "Service_46","Service_1","Service_31","Service_41","Service_10",
        "Service_9","Service_16","Service_18","Service_29","Service_50",
        "Service_36","Service_23","Service_47","Service_5","Service_33"
    ]

    categories = ["Hair", "Nails", "Massage", "Facial", "Makeup"]

    for start in range(0, total, batch_size):
        data = []
        for _ in range(batch_size):
            service_name = random.choice(service_names)
            category = random.choice(categories)
            price = round(random.uniform(50, 500), 2)
            data.append((service_name, category, price))
        cursor.executemany(sql, data)
        conn.commit()
        print(f"Inserted {start + batch_size} / {total} services")

    print("✅ Exactly 1,000,000 rows inserted successfully!")


if __name__ == "__main__":
    conn = create_connection()
    if conn:
        insert_large_services(conn, total=1000000, batch_size=5000)
        conn.close()
