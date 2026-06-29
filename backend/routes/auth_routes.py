from fastapi import APIRouter, HTTPException
from pydantic import BaseModel
from database.connection import get_connection
import random
from datetime import datetime, timedelta, date
import jwt

router = APIRouter(
    prefix="/api/auth",
    tags=["Authentication"]
)

# JWT Secret Key (In production, use environment variable)
JWT_SECRET = "your-secret-key-change-in-production"
JWT_ALGORITHM = "HS256"

# Request Models
class OTPRequest(BaseModel):
    mobile_number: str

class OTPVerifyRequest(BaseModel):
    mobile_number: str
    otp: str

class RegisterRequest(BaseModel):
    mobile_number: str
    name: str
    email: str
    date_of_birth: str = None
    role: str = "player"
    gender: str = "other"

# In-memory OTP storage (In production, use Redis or database)
otp_storage = {}

def generate_otp():
    """Generate a 6-digit OTP"""
    return str(random.randint(100000, 999999))

def create_jwt_token(user_data: dict):
    """Create JWT token for user"""
    payload = {
        "user_id": user_data.get("user_id"),
        "mobile_number": user_data.get("mobile_number"),
        "username": user_data.get("username"),
        "exp": datetime.utcnow() + timedelta(days=7)
    }
    token = jwt.encode(payload, JWT_SECRET, algorithm=JWT_ALGORITHM)
    return token

@router.post("/send-otp")
def send_otp(request: OTPRequest):
    """Send OTP to mobile number (Demo: returns OTP in response)"""
    mobile_number = request.mobile_number
    
    # Validate mobile number format
    if len(mobile_number) != 10 or not mobile_number.isdigit():
        raise HTTPException(status_code=400, detail="Invalid mobile number format")
    
    # Generate and store OTP
    otp = generate_otp()
    otp_storage[mobile_number] = {
        "otp": otp,
        "timestamp": datetime.utcnow()
    }
    
    # In production, send SMS here
    # For demo, return OTP in response
    return {
        "success": True,
        "message": "OTP sent successfully",
        "otp": otp,  # Remove this in production
        "demo_otp": otp
    }

@router.post("/verify-otp")
def verify_otp(request: OTPVerifyRequest):
    """Verify OTP and login/register user"""
    mobile_number = request.mobile_number
    otp = request.otp
    
    # Check if OTP exists and is valid
    if mobile_number not in otp_storage:
        raise HTTPException(status_code=400, detail="OTP not sent or expired")
    
    stored_otp_data = otp_storage[mobile_number]
    
    # Check if OTP is expired (5 minutes)
    if (datetime.utcnow() - stored_otp_data["timestamp"]).total_seconds() > 300:
        del otp_storage[mobile_number]
        raise HTTPException(status_code=400, detail="OTP expired")
    
    # Verify OTP
    if stored_otp_data["otp"] != otp:
        raise HTTPException(status_code=400, detail="Invalid OTP")
    
    # Check if user exists in database
    conn = get_connection()
    cursor = conn.cursor()
    
    cursor.execute(
        "SELECT user_id, name, mobile_number, email, role FROM users WHERE mobile_number = %s",
        (mobile_number,)
    )
    user = cursor.fetchone()
    
    cursor.close()
    conn.close()
    
    # Clear OTP after successful verification
    del otp_storage[mobile_number]
    
    if user:
        # User exists - login
        user_data = {
            "user_id": user[0],
            "username": user[1],
            "mobile_number": user[2],
            "email": user[3]
        }
        token = create_jwt_token(user_data)
        
        return {
            "success": True,
            "message": "Login successful",
            "token": token,
            "user": {
                "id": str(user[0]),
                "name": user[1],
                "email": user[3],
                "mobile_number": user[2],
                "role": user[4] if user[4] else "user"
            }
        }
    else:
        # User doesn't exist - return flag to complete registration
        return {
            "success": True,
            "message": "OTP verified. Please complete registration",
            "requires_registration": True,
            "mobile_number": mobile_number
        }

@router.post("/register")
def register(request: RegisterRequest):
    """Complete user registration after OTP verification"""
    mobile_number = request.mobile_number
    name = request.name
    email = request.email
    date_of_birth = request.date_of_birth
    role = request.role if request.role in ["player", "host"] else "player"
    gender = request.gender if request.gender in ["male", "female", "other"] else "other"
    
    # Check if user already exists
    conn = get_connection()
    cursor = conn.cursor()
    
    cursor.execute(
        "SELECT user_id FROM users WHERE mobile_number = %s",
        (mobile_number,)
    )
    existing_user = cursor.fetchone()
    
    if existing_user:
        cursor.close()
        conn.close()
        raise HTTPException(status_code=400, detail="User already exists")
    
    # Parse date of birth if provided
    dob = None
    if date_of_birth:
        try:
            dob = datetime.strptime(date_of_birth, "%Y-%m-%d").date()
        except:
            dob = date(2000, 1, 1)
    else:
        dob = date(2000, 1, 1)
    
    # Create new user
    cursor.execute(
        """
        INSERT INTO users (name, email, mobile_number, date_of_birth, role, gender)
        VALUES (%s, %s, %s, %s, %s, %s)
        """,
        (name, email, mobile_number, dob, role, gender)
    )
    
    conn.commit()
    
    # Get the created user
    cursor.execute(
        "SELECT user_id, name, mobile_number, email, date_of_birth, role FROM users WHERE mobile_number = %s",
        (mobile_number,)
    )
    user = cursor.fetchone()
    
    cursor.close()
    conn.close()
    
    # Generate JWT token
    user_data = {
        "user_id": user[0],
        "name": user[1],
        "mobile_number": user[2],
        "email": user[3]
    }
    token = create_jwt_token(user_data)
    
    return {
        "success": True,
        "message": "Registration successful",
        "token": token,
        "user": {
            "id": str(user[0]),
            "name": user[1],
            "mobile_number": user[2],
            "email": user[3],
            "date_of_birth": str(user[4]) if user[4] else None,
            "role": user[5]
        }
    }
