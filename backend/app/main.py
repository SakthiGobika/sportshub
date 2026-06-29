from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from routes.user_routes import router as user_router
from routes.tournament_routes import router as tournament_router
from routes.registration_routes import router as registration_router
from routes.auth_routes import router as auth_router



app = FastAPI()

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # In production, specify exact origins
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(user_router)
app.include_router(tournament_router)
app.include_router(registration_router)
app.include_router(auth_router)

@app.get("/")
def home():
    return {"message": "SportsHub API Running"}

# @app.get("/test-db")
# def test_db():
#     conn = get_connection()
#     conn.close()
#     return {"message": "Database Connected Successfully"}
