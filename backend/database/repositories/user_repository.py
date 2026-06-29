from database.connection import get_connection


def get_all_users():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT * FROM users")

    users = cursor.fetchall()

    cursor.close()
    conn.close()

    return users


def get_user_by_id(user_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT * FROM users WHERE user_id = %s",
        (user_id,)
    )

    user = cursor.fetchone()

    cursor.close()
    conn.close()

    return user
def create_user(
    name,
    email,
    mobile_number,
    date_of_birth,
    role
):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO users
        (
            name,
            email,
            mobile_number,
            date_of_birth,
            role
        )
        VALUES (%s,%s,%s,%s,%s)
        RETURNING user_id
        """,
        (
            name,
            email,
            mobile_number,
            date_of_birth,
            role
        )
    )

    user_id = cursor.fetchone()[0]

    conn.commit()

    cursor.close()
    conn.close()

    return user_id

def get_user_by_mobile(mobile_number):
    connection = get_connection()
    cursor = connection.cursor()

    cursor.execute(
        """
        SELECT user_id
        FROM users
        WHERE mobile_number = %s
        """,
        (mobile_number,)
    )

    user = cursor.fetchone()

    cursor.close()
    connection.close()

    return user