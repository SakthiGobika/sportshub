"""
Script to add gender column to users table
"""
import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from database.connection import get_connection

def add_gender_column():
    """Add gender column to users table if it doesn't exist"""
    conn = get_connection()
    cursor = conn.cursor()
    
    try:
        # Check if column exists
        cursor.execute("""
            SELECT column_name 
            FROM information_schema.columns 
            WHERE table_name = 'users' AND column_name = 'gender'
        """)
        
        column_exists = cursor.fetchone()
        
        if not column_exists:
            print("Adding gender column to users table...")
            cursor.execute("""
                ALTER TABLE users 
                ADD COLUMN gender VARCHAR(10) DEFAULT 'other'
            """)
            conn.commit()
            print("Gender column added successfully!")
        else:
            print("Gender column already exists in users table")
            
    except Exception as e:
        print(f"Error adding gender column: {e}")
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    add_gender_column()
