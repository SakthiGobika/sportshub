from database.connection import get_connection


def create_tournament_document(
    tournament_id,
    document_type,
    content
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO tournament_documents (
            tournament_id,
            document_type,
            content
        )
        VALUES (%s, %s, %s)
        RETURNING document_id;
        """,
        (
            tournament_id,
            document_type,
            content
        )
    )

    document_id = cursor.fetchone()[0]

    conn.commit()

    cursor.close()
    conn.close()

    return document_id


def fetch_documents_by_tournament(
    tournament_id
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT
        document_id,
        tournament_id,
        document_type,
        content,
        created_at
        FROM tournament_documents
        WHERE tournament_id = %s
        ORDER BY document_id;
        """,
        (tournament_id,)
    )

    documents = cursor.fetchall()

    cursor.close()
    conn.close()

    return documents


def fetch_document_by_type(
    tournament_id,
    document_type
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        SELECT
        document_id,
        tournament_id,
        document_type,
        content,
        created_at
        FROM tournament_documents
        WHERE tournament_id = %s
        AND document_type = %s;
        """,
        (
            tournament_id,
            document_type
        )
    )

    document = cursor.fetchone()

    cursor.close()
    conn.close()

    return document


def update_tournament_document(
    tournament_id,
    document_type,
    content
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        UPDATE tournament_documents
        SET content = %s
        WHERE tournament_id = %s
        AND document_type = %s;
        """,
        (
            content,
            tournament_id,
            document_type
        )
    )

    conn.commit()

    cursor.close()
    conn.close()


def delete_tournament_documents(
    tournament_id
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        DELETE FROM tournament_documents
        WHERE tournament_id = %s;
        """,
        (tournament_id,)
    )

    conn.commit()

    cursor.close()
    conn.close()