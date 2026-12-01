# SportsHub

SportsHub is a tournament management prototype with a FastAPI backend and a Flutter client. The backend provides routes for OTP-based authentication, users, tournaments, and tournament registrations. The Flutter app includes registration, sign-in, a tournament dashboard, and a tournament creation screen.

| Component | Entry point | Role |
| --- | --- | --- |
| [Backend](backend/) | [app/main.py](backend/app/main.py) | FastAPI app backed by PostgreSQL |
| [Flutter app](flutter_app/) | [lib/main.dart](flutter_app/lib/main.dart) | User interface and HTTP client |
| [Agent](backend/agent/) and [retrieval](backend/rag/) | [agent_executer.py](backend/agent/agent_executer.py) | Intent detection, context building, and response generation with Groq and ChromaDB components |

## Local development

Use Python 3.11, PostgreSQL, and the Flutter SDK. The application uses demo OTPs returned in API responses. Run it locally with fictional account details.

1. Create a PostgreSQL database named `sportshub`.
2. From `backend/`, create and activate a Python virtual environment. Install the HTTP app dependencies with `python -m pip install -r requirements.txt`.
3. Copy `backend/.env.example` to `backend/.env` and set `DATABASE_URL` to your local database connection string.
4. From `backend/`, run the schema against the new database. Use the same connection string you put in `.env`:

   ```sh
   psql "your-database-url" -v ON_ERROR_STOP=1 -f database/schema.sql
   python -m uvicorn app.main:app --reload
   ```

Open `http://localhost:8000/docs` to try the HTTP routes. In a separate terminal, point [ApiService.baseUrl](flutter_app/lib/services/api_service.dart) at a backend address reachable from your target device, then run `flutter pub get` and `flutter run` from `flutter_app/`.

## Backend workflow test

Use a disposable PostgreSQL database initialized with the schema above. Set `DATABASE_URL` to that database and run from `backend/`:

```sh
python -m pip install -r requirements-dev.txt
python -m pytest -q tests/test_http_workflow.py
```

The test requests and verifies a demo OTP, creates a host account, then creates and reads back a tournament. The scripts under [backend/tests](backend/tests/) that use external services can be run individually with their respective dependencies.

The separate agent modules use Groq, ChromaDB, and sentence-transformers. Set `GROQ_API_KEY` when using code that calls Groq.
