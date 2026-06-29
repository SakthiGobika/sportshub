"""
Script to create tournament_registrations table
"""
import sys
import os
sys.path.append(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from database.connection import get_connection

def create_tournament_registrations_table():
    """Create tournament_registrations table if it doesn't exist"""
    conn = get_connection()
    cursor = conn.cursor()
    
    try:
        # Check if table exists
        cursor.execute("""
            SELECT table_name 
            FROM information_schema.tables 
            WHERE table_name = 'tournament_registrations'
        """)
        
        table_exists = cursor.fetchone()
        
        if not table_exists:
            print("Creating tournament_registrations table...")
            cursor.execute("""
                CREATE TABLE tournament_registrations (
                    registration_id SERIAL PRIMARY KEY,
                    tournament_id INTEGER NOT NULL,
                    user_id INTEGER NOT NULL,
                    registration_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
                    status VARCHAR(20) DEFAULT 'registered',
                    UNIQUE(tournament_id, user_id),
                    FOREIGN KEY (tournament_id) REFERENCES tournaments(tournament_id),
                    FOREIGN KEY (user_id) REFERENCES users(user_id)
                )
            """)
            conn.commit()
            print("tournament_registrations table created successfully!")
        else:
            print("tournament_registrations table already exists")
            
    except Exception as e:
        print(f"Error creating tournament_registrations table: {e}")
        conn.rollback()
    finally:
        cursor.close()
        conn.close()

if __name__ == "__main__":
    create_tournament_registrations_table()
