from fastapi import APIRouter, HTTPException
from pydantic import BaseModel

from database.connection import get_connection

router = APIRouter(
    prefix="/registrations",
    tags=["Registrations"]
)


class RegistrationCreate(BaseModel):
    tournament_id: int
    user_id: int
    registration_status: str


# CREATE REGISTRATION
@router.post("/")
def create_registration(registration: RegistrationCreate):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        INSERT INTO registrations (
            tournament_id,
            user_id,
            registration_status
        )
        VALUES (%s, %s, %s)
        RETURNING registration_id
    """, (
        registration.tournament_id,
        registration.user_id,
        registration.team_name,
        registration.registration_status
    ))

    registration_id = cursor.fetchone()[0]

    conn.commit()

    cursor.close()
    conn.close()

    return {
        "message": "Registration created successfully",
        "registration_id": registration_id
    }


# GET ALL REGISTRATIONS
@router.get("/")
def get_registrations():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM registrations
        ORDER BY registration_id
    """)

    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()

    registrations = [
        dict(zip(columns, row))
        for row in rows
    ]

    cursor.close()
    conn.close()

    return registrations


# GET REGISTRATION BY ID
@router.get("/{registration_id}")
def get_registration(registration_id: int):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM registrations
        WHERE registration_id = %s
    """, (registration_id,))

    row = cursor.fetchone()

    if not row:
        cursor.close()
        conn.close()

        raise HTTPException(
            status_code=404,
            detail="Registration not found"
        )

    columns = [desc[0] for desc in cursor.description]

    registration = dict(zip(columns, row))

    cursor.close()
    conn.close()

    return registration


# UPDATE REGISTRATION
@router.put("/{registration_id}")
def update_registration(
    registration_id: int,
    registration: RegistrationCreate
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        UPDATE registrations
        SET
            tournament_id = %s,
            user_id = %s,
            registration_status = %s
        WHERE registration_id = %s
    """, (
        registration.tournament_id,
        registration.user_id,
        registration.registration_status,
        registration_id
    ))

    conn.commit()

    cursor.close()
    conn.close()

    return {
        "message": "Registration updated successfully"
    }