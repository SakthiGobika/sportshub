from fastapi import APIRouter, Depends, HTTPException
from pydantic import BaseModel
from datetime import date

from database.connection import get_connection
from app.dependencies import get_host_user, get_current_user

router = APIRouter(
    prefix="/tournaments",
    tags=["Tournaments"]
)

class TournamentCreate(BaseModel):
    host_id: int
    title: str
    sport: str
    location: str
    start_date: date
    end_date: date
    registration_deadline: date
    tournament_type: str
    max_teams: int
    entry_fee: float
    status: str

class TournamentRegistration(BaseModel):
    tournament_id: int


@router.post("/")
def create_tournament(tournament: TournamentCreate, current_user: dict = Depends(get_host_user)):
    conn = get_connection()
    cursor = conn.cursor()

    # Use authenticated user's ID as host_id
    host_id = current_user["user_id"]

    cursor.execute("""
        INSERT INTO tournaments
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
            status
        )
        VALUES (%s,%s,%s,%s,%s,%s,%s,%s,%s,%s,%s)
        RETURNING tournament_id
    """, (
        host_id,
        tournament.title,
        tournament.sport,
        tournament.location,
        tournament.start_date,
        tournament.end_date,
        tournament.registration_deadline,
        tournament.tournament_type,
        tournament.max_teams,
        tournament.entry_fee,
        tournament.status
    ))

    tournament_id = cursor.fetchone()[0]

    conn.commit()
    cursor.close()
    conn.close()

    return {
        "message": "Tournament created successfully",
        "tournament_id": tournament_id
    }
    
@router.get("/")
def get_tournaments():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM tournaments
        ORDER BY tournament_id
    """)

    columns = [desc[0] for desc in cursor.description]
    rows = cursor.fetchall()

    tournaments = [
        dict(zip(columns, row))
        for row in rows
    ]

    cursor.close()
    conn.close()

    return tournaments

from fastapi import HTTPException

@router.get("/{tournament_id}")
def get_tournament(tournament_id: int):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        SELECT *
        FROM tournaments
        WHERE tournament_id = %s
    """, (tournament_id,))

    row = cursor.fetchone()

    if not row:
        cursor.close()
        conn.close()

        raise HTTPException(
            status_code=404,
            detail="Tournament not found"
        )

    columns = [desc[0] for desc in cursor.description]

    tournament = dict(zip(columns, row))

    cursor.close()
    conn.close()

    return tournament

@router.put("/{tournament_id}")
def update_tournament(
    tournament_id: int,
    tournament: TournamentCreate
):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("""
        UPDATE tournaments
        SET
            host_id = %s,
            title = %s,
            sport = %s,
            location = %s,
            start_date = %s,
            end_date = %s,
            registration_deadline = %s,
            tournament_type = %s,
            max_teams = %s,
            entry_fee = %s,
            status = %s
        WHERE tournament_id = %s
    """, (
        tournament.host_id,
        tournament.title,
        tournament.sport,
        tournament.location,
        tournament.start_date,
        tournament.end_date,
        tournament.registration_deadline,
        tournament.tournament_type,
        tournament.max_teams,
        tournament.entry_fee,
        tournament.status,
        tournament_id
    ))

    conn.commit()

    cursor.close()
    conn.close()

    return {
        "message": "Tournament updated successfully"
    }

@router.post("/{tournament_id}/register")
def register_for_tournament(
    tournament_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Register current user for a tournament"""
    conn = get_connection()
    cursor = conn.cursor()
    
    try:
        # Check if tournament exists
        cursor.execute(
            "SELECT tournament_id, max_teams FROM tournaments WHERE tournament_id = %s",
            (tournament_id,)
        )
        tournament = cursor.fetchone()
        
        if not tournament:
            cursor.close()
            conn.close()
            raise HTTPException(status_code=404, detail="Tournament not found")
        
        # Check if user is already registered
        cursor.execute(
            """
            SELECT registration_id FROM tournament_registrations 
            WHERE tournament_id = %s AND user_id = %s
            """,
            (tournament_id, current_user["user_id"])
        )
        existing_registration = cursor.fetchone()
        
        if existing_registration:
            cursor.close()
            conn.close()
            raise HTTPException(status_code=400, detail="Already registered for this tournament")
        
        # Check if tournament is full
        cursor.execute(
            """
            SELECT COUNT(*) FROM tournament_registrations 
            WHERE tournament_id = %s AND status = 'registered'
            """,
            (tournament_id,)
        )
        current_registrations = cursor.fetchone()[0]
        
        if current_registrations >= tournament[1]:
            cursor.close()
            conn.close()
            raise HTTPException(status_code=400, detail="Tournament is full")
        
        # Register user
        cursor.execute(
            """
            INSERT INTO tournament_registrations (tournament_id, user_id, status)
            VALUES (%s, %s, 'registered')
            RETURNING registration_id
            """,
            (tournament_id, current_user["user_id"])
        )
        
        registration_id = cursor.fetchone()[0]
        conn.commit()
        
        cursor.close()
        conn.close()
        
        return {
            "message": "Successfully registered for tournament",
            "registration_id": registration_id
        }
        
    except HTTPException:
        raise
    except Exception as e:
        conn.rollback()
        cursor.close()
        conn.close()
        raise HTTPException(status_code=500, detail=str(e))

@router.get("/{tournament_id}/registrations")
def get_tournament_registrations(
    tournament_id: int,
    current_user: dict = Depends(get_current_user)
):
    """Get all registrations for a tournament"""
    conn = get_connection()
    cursor = conn.cursor()
    
    try:
        # Check if tournament exists and user is the host
        cursor.execute(
            """
            SELECT host_id FROM tournaments 
            WHERE tournament_id = %s
            """,
            (tournament_id,)
        )
        tournament = cursor.fetchone()
        
        if not tournament:
            cursor.close()
            conn.close()
            raise HTTPException(status_code=404, detail="Tournament not found")
        
        # Only host can view registrations
        if tournament[0] != current_user["user_id"]:
            cursor.close()
            conn.close()
            raise HTTPException(status_code=403, detail="Only tournament host can view registrations")
        
        # Get registrations
        cursor.execute(
            """
            SELECT tr.registration_id, tr.tournament_id, tr.user_id, 
                   tr.registration_date, tr.status,
                   u.name, u.mobile_number, u.email, u.gender
            FROM tournament_registrations tr
            JOIN users u ON tr.user_id = u.user_id
            WHERE tr.tournament_id = %s
            ORDER BY tr.registration_date
            """,
            (tournament_id,)
        )
        
        columns = [desc[0] for desc in cursor.description]
        rows = cursor.fetchall()
        
        registrations = [
            dict(zip(columns, row))
            for row in rows
        ]
        
        cursor.close()
        conn.close()
        
        return registrations
        
    except HTTPException:
        raise
    except Exception as e:
        cursor.close()
        conn.close()
        raise HTTPException(status_code=500, detail=str(e))