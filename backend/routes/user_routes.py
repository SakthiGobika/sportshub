from fastapi import APIRouter
from pydantic import BaseModel
from database.connection import get_connection
from datetime import date

router = APIRouter(
    prefix="/users",
    tags=["Users"]
)


# Request Models
class UserCreate(BaseModel):
    name: str
    email: str
    mobile_number: str
    date_of_birth: date
    role: str


class UserUpdate(BaseModel):
    name: str
    email: str
    mobile_number: str
    role: str


# GET ALL USERS
@router.get("/")
def get_users():
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute("SELECT * FROM users")
    users = cursor.fetchall()

    cursor.close()
    conn.close()

    return {"users": users}


# CREATE USER
@router.post("/")
def create_user(user: UserCreate):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        INSERT INTO users
        (name, email, date_of_birth, mobile_number, role)
        VALUES (%s, %s, %s, %s, %s)
        """,
        (
            user.name,
            user.email,
            user.date_of_birth,
            user.mobile_number,
            user.role
        )
    )

    conn.commit()

    cursor.close()
    conn.close()

    return {"message": "User created successfully"}


# UPDATE USER
@router.put("/{user_id}")
def update_user(user_id: int, user: UserUpdate):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        """
        UPDATE users
        SET name=%s,
            email=%s,
            mobile_number=%s,
            role=%s
        WHERE user_id=%s
        """,
        (
            user.name,
            user.email,
            user.mobile_number,
            user.role,
            user_id
        )
    )

    conn.commit()

    cursor.close()
    conn.close()

    return {"message": "User updated successfully"}


# DELETE USER
@router.delete("/{user_id}")
def delete_user(user_id: int):
    conn = get_connection()
    cursor = conn.cursor()

    cursor.execute(
        "DELETE FROM users WHERE user_id = %s",
        (user_id,)
    )

    conn.commit()

    cursor.close()
    conn.close()

    return {"message": "User deleted successfully"}