from fastapi import Header, HTTPException, Depends
import jwt
from database.connection import get_connection

JWT_SECRET = "your-secret-key-change-in-production"
JWT_ALGORITHM = "HS256"

async def get_current_user(authorization: str = Header(...)):
    """Verify JWT token and return user information"""
    try:
        if not authorization.startswith("Bearer "):
            raise HTTPException(status_code=401, detail="Invalid authorization header")
        
        token = authorization.split(" ")[1]
        payload = jwt.decode(token, JWT_SECRET, algorithms=[JWT_ALGORITHM])
        
        user_id = payload.get("user_id")
        if user_id is None:
            raise HTTPException(status_code=401, detail="Invalid token")
        
        # Get user from database to verify role
        conn = get_connection()
        cursor = conn.cursor()
        
        cursor.execute(
            "SELECT user_id, name, mobile_number, email, role FROM users WHERE user_id = %s",
            (user_id,)
        )
        user = cursor.fetchone()
        
        cursor.close()
        conn.close()
        
        if not user:
            raise HTTPException(status_code=401, detail="User not found")
        
        return {
            "user_id": user[0],
            "name": user[1],
            "mobile_number": user[2],
            "email": user[3],
            "role": user[4]
        }
        
    except jwt.ExpiredSignatureError:
        raise HTTPException(status_code=401, detail="Token expired")
    except jwt.InvalidTokenError:
        raise HTTPException(status_code=401, detail="Invalid token")
    except Exception as e:
        raise HTTPException(status_code=401, detail=str(e))

async def get_host_user(current_user: dict = Depends(get_current_user)):
    """Verify that the current user has host role"""
    if current_user.get("role") != "host":
        raise HTTPException(
            status_code=403, 
            detail="Only hosts can create tournaments"
        )
    return current_user
