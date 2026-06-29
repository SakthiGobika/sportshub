from database.connection import get_connection


def get_all_registrations():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT * FROM registrations")

    registrations = cursor.fetchall()

    cursor.close()
    conn.close()

    return registrations


def get_registrations_by_mobile_and_dob(
    mobile_number,
    date_of_birth
):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT
            t.title,
            r.registration_status
        FROM users u
        JOIN registrations r
            ON u.user_id = r.user_id
        JOIN tournaments t
            ON t.tournament_id = r.tournament_id
        WHERE u.mobile_number = %s
        AND u.date_of_birth = %s
        """,
        (mobile_number, date_of_birth)
    )

    registrations = cursor.fetchall()

    cursor.close()
    conn.close()

    return registrations
def get_registration_by_id(registration_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT * FROM registrations WHERE registration_id = %s",
        (registration_id,)
    )

    registration = cursor.fetchone()

    cursor.close()
    conn.close()

    return registration

def create_registration(
    tournament_id,
    user_id,
    team_name=None,
    registration_status="pending"
):

    conn = get_connection()
    cursor = conn.cursor()
    cursor.execute(
    """
    INSERT INTO registrations(
        tournament_id,
        user_id,
        team_name,
        registration_status
    )
    VALUES (%s,%s,%s,%s)
    RETURNING registration_id
    """,
    (
        tournament_id,
        user_id,
        team_name,
        "Pending"
    )
)

    registration_id = cursor.fetchone()[0]

    conn.commit()

    cursor.close()
    conn.close()

    return registration_id

def get_registration_by_id(registration_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT * FROM registrations WHERE registration_id = %s",
        (registration_id,)
    )

    registration = cursor.fetchone()

    cursor.close()
    conn.close()

    return registration