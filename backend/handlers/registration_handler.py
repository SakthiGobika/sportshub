from streamlit import user

from services.user_service import fetch_user_by_mobile
from services.registration_service import (
    register_user
)

from services.tournament_service import (
    fetch_tournament_by_name
)

from memory.session_manager import (
    update_state,
    save_data,
    clear_session
)
from services.user_service import fetch_user_by_mobile

def handle_registration_workflow(
    message,
    user_id,
    session
):

    if session["state"] == "awaiting_tournament":

        tournament = fetch_tournament_by_name(message)

        if not tournament:
            return "Tournament not found. Please choose from the list."

        registration_data = {
            "tournament_id": tournament[0],
            "tournament_name": tournament[2]
        }

        save_data(
            user_id,
            "registration_data",
            registration_data
        )

        participation_mode = tournament[13]

        if participation_mode == "team":

            update_state(
                user_id,
                "awaiting_team_name"
            )

            return "Please provide Team Name"

        update_state(
            user_id,
            "awaiting_name"
        )

        return "Please provide Name"

    if session["state"] == "awaiting_team_name":

        data = session["data"]["registration_data"]

        data["team_name"] = message

        save_data(
                user_id,
                "registration_data",
                data
            )

        update_state(
                user_id,
                "awaiting_name"
            )

        return "Please provide Name"

    if session["state"] == "awaiting_name":

        data = session["data"]["registration_data"]

        data["name"] = message

        save_data(
                user_id,
                "registration_data",
                data
            )

        update_state(
                user_id,
                "awaiting_mobile"
            )

        return "Please provide Mobile Number"

    if session["state"] == "awaiting_mobile":

        data = session["data"]["registration_data"]

        data["mobile"] = message

        save_data(
                user_id,
                "registration_data",
                data
            )

        update_state(
                user_id,
                "confirm_registration"
            )

        summary = f"""
            Registration Summary

            ✓ Tournament: {data['tournament_name']}
            ✓ Name: {data['name']}
            ✓ Mobile Number: {data['mobile']}
            """

        if "team_name" in data:
            summary += f"✓ Team Name: {data['team_name']}\n"

        summary += "\nWould you like me to submit this registration? (Yes/No)"

        return summary


def handle_registration_confirmation(
    message,
    user_id,
    session
):

    if message.lower() == "yes":

        data = session["data"]["registration_data"]
        
        user = fetch_user_by_mobile(data["mobile"])
        if not user:
            clear_session(user_id)
            return "No user found with this mobile number. Please create a profile first."
        actual_user_id = user[0]

        registration_id = register_user(
        tournament_id=data["tournament_id"],
        user_id=actual_user_id,
        team_name=data.get("team_name")
)

        clear_session(user_id)

        return f"""
    Registration Successful

    ✓ Registration ID: {registration_id}
    ✓ Tournament: {data['tournament_name']}
    ✓ Status: Confirmed
    """

    elif message.lower() == "no":

        clear_session(user_id)

        return "Registration cancelled."

    return "Please reply with Yes or No."