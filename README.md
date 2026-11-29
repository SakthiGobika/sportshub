# SportsHub

SportsHub is a tournament management prototype with a FastAPI backend and a Flutter client. The backend provides routes for OTP-based authentication, users, tournaments, and tournament registrations. The Flutter app includes registration, sign-in, a tournament dashboard, and a tournament creation screen.

| Component | Entry point | Role |
| --- | --- | --- |
| [Backend](backend/) | [app/main.py](backend/app/main.py) | FastAPI app backed by PostgreSQL |
| [Flutter app](flutter_app/) | [lib/main.dart](flutter_app/lib/main.dart) | User interface and HTTP client |
| [Agent](backend/agent/) and [retrieval](backend/rag/) | [agent_executer.py](backend/agent/agent_executer.py) | Intent detection, context building, and response generation with Groq and ChromaDB components |

## Local development

Use Python, PostgreSQL, and the Flutter SDK. Review [the database connection](backend/database/connection.py) and provision a local database with the tables expected by the backend routes before trying registration or tournament workflows. Agent components that call Groq read `GROQ_API_KEY` from the environment.

The checked-in `requirements.txt` is empty. Install the dependencies used by the HTTP app and start it from the repository root:

```sh
cd backend
python -m pip install fastapi uvicorn psycopg2-binary PyJWT
python -m uvicorn app.main:app --reload
```

Open `http://localhost:8000/docs` to see the routes registered by the running backend.

In a second terminal, point [ApiService.baseUrl](flutter_app/lib/services/api_service.dart) to a backend address reachable from your target device, then run:

```sh
cd flutter_app
flutter pub get
flutter run
```

The separate agent code also imports `python-dotenv`, `groq`, `chromadb`, and `sentence-transformers`.

See the [Flutter README](flutter_app/README.md) for details on client structure and state management.
