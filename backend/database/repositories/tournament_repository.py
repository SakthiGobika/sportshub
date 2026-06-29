

from database.connection import get_connection


def get_all_tournaments():

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT * FROM tournaments")

    tournaments = cursor.fetchall()

    cursor.close()
    conn.close()

    return tournaments


def get_tournament_by_id(tournament_id):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "SELECT * FROM tournaments WHERE tournament_id = %s",
        (tournament_id,)
    )

    tournament = cursor.fetchone()

    cursor.close()
    conn.close()

    return tournament

def get_tournament_by_name(title):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT *
        FROM tournaments
        WHERE LOWER(title)=LOWER(%s)
        """,
        (title,)
    )

    tournament = cursor.fetchone()

    cursor.close()
    conn.close()

    return tournament

def create_tournament(
    host_id,
    title,
    sport,
    location,
    start_date,
    end_date,
    registration_deadline,
    tournament_type,
    max_teams,
    entry_fee,
    participation_mode
):

    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO tournaments (
            host_id,
            title,
            sport,
            location,
            start_date,
            end_date,
            registration_deadline,
            tournament_type,
            max_teams,
            entry_fee,
            status,
            participation_mode
        )
        VALUES (
            %s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s
        )
        RETURNING tournament_id
        """,
        (
            host_id,
            title,
            sport,
            location,
            start_date,
            end_date,
            registration_deadline,
            tournament_type,
            max_teams,
            entry_fee,
            "Open",
            participation_mode,
        )
    )

    tournament_id = cursor.fetchone()[0]

    conn.commit()

    cursor.close()
    conn.close()

    return tournament_id