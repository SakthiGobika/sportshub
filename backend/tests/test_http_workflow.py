from datetime import date
from uuid import uuid4

from fastapi.testclient import TestClient

from app.main import app


def test_host_creates_and_reads_tournament():
    mobile_number = str(uuid4().int % 10**10).zfill(10)
    payload = {
        "mobile_number": mobile_number,
        "name": "Demo Host",
        "email": f"{mobile_number}@example.com",
        "role": "host",
    }

    with TestClient(app) as client:
        otp_response = client.post("/api/auth/send-otp", json={"mobile_number": mobile_number})
        assert otp_response.status_code == 200, otp_response.text
        verification = client.post(
            "/api/auth/verify-otp",
            json={"mobile_number": mobile_number, "otp": otp_response.json()["demo_otp"]},
        )
        assert verification.status_code == 200, verification.text
        assert verification.json()["requires_registration"] is True

        host = client.post("/api/auth/register", json=payload)
        assert host.status_code == 200, host.text
        host_data = host.json()

        today = date.today().isoformat()
        tournament = {
            "host_id": int(host_data["user"]["id"]),
            "title": "Demo Open",
            "sport": "Badminton",
            "location": "Demo Venue",
            "start_date": today,
            "end_date": today,
            "registration_deadline": today,
            "tournament_type": "knockout",
            "max_teams": 8,
            "entry_fee": 0,
            "status": "upcoming",
        }
        created = client.post(
            "/tournaments/",
            json=tournament,
            headers={"Authorization": f"Bearer {host_data['token']}"},
        )
        assert created.status_code == 200, created.text

        tournament_id = created.json()["tournament_id"]
        result = client.get(f"/tournaments/{tournament_id}")
        assert result.status_code == 200, result.text
        assert result.json()["title"] == tournament["title"]
        assert result.json()["host_id"] == tournament["host_id"]
