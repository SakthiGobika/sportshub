from database.connection import get_connection


def get_profile_by_mobile_and_dob(
    mobile_number,
    date_of_birth
):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT *
        FROM users
        WHERE mobile_number = %s
        AND date_of_birth = %s
        """,
        (mobile_number, date_of_birth)
    )

    profile = cursor.fetchone()

    cursor.close()
    conn.close()

    return profile

from database.connection import get_connection


def get_profile(user_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT * FROM users WHERE user_id = %s",
        (user_id,)
    )

    profile = cursor.fetchone()

    cursor.close()
    conn.close()

    return profile


def get_profile_by_mobile_and_dob(
    mobile_number,
    date_of_birth
):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT *
        FROM users
        WHERE mobile_number = %s
        AND date_of_birth = %s
        """,
        (mobile_number, date_of_birth)
    )

    profile = cursor.fetchone()

    cursor.close()
    conn.close()

    return profile