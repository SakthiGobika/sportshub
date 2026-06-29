from database.connection import get_connection

try:
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT * FROM users")
    rows = cursor.fetchall()

    print("Database Connected Successfully")
    print(rows)

    cursor.close()
    conn.close()

except Exception as e:
    print("Error:", e)