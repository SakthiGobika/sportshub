from agent.intent_detector import detect_intent
from agent.context_builder import build_context
from agent.response_generator import generate_response


from services.tournament_service import fetch_all_tournaments

from memory.session_manager import get_session, update_state, save_data

from handlers.tournament_handler import (
    handle_tournament_creation,
    handle_tournament_confirmation,
    start_tournament_creation,
)

from handlers.registration_handler import (
    handle_registration_workflow,
    handle_registration_confirmation,
)

from handlers.profile_handler import (
    handle_profile_creation,
    handle_profile_confirmation,
    handle_profile_lookup,
)


def handle_message(message):

    user_id = 1

    session = get_session(user_id)

    # ==========================================
    # TOURNAMENT WORKFLOW
    # ==========================================

    if session["state"] == "create_tournament":
        return handle_tournament_creation(message, user_id, session)
    if session["state"] == "confirm_create_tournament":
        return handle_tournament_confirmation(message, user_id, session)

        # ==========================================
        # REGISTRATION WORKFLOW
        # ==========================================

    if session["state"] in [
            "awaiting_tournament",
            "awaiting_team_name",
            "awaiting_name",
            "awaiting_mobile",
        ]:
            return handle_registration_workflow(message, user_id, session)

    if session["state"] == "confirm_registration":
        return handle_registration_confirmation(message, user_id, session)

        # ==========================================
        # PROFILE WORKFLOW
        # ==========================================

    if session["state"] == "create_user":
        return handle_profile_creation(message, user_id, session)

    if session["state"] == "confirm_create_user":
        return handle_profile_confirmation(message, user_id, session)

    if session["state"] in ["profile_mobile", "profile_dob"]:
        return handle_profile_lookup(message, user_id, session)

        # ==========================================
        # INTENT DETECTION
        # ==========================================

    intent = detect_intent(message)
    print(f"Detected Intent: {intent}")

        # ==========================================
        # CREATE TOURNAMENT
        # ==========================================

    if intent == "create_tournament":
        return start_tournament_creation(user_id)


# ==========================================
# CREATE PROFILE
# ==========================================

    if intent == "create_user":
        update_state(user_id, "create_user")

        save_data(user_id, "current_field", "name")

        save_data(user_id, "user_data", {})
        return """
Profile Creation

Please provide Name.
"""

# ==========================================
# REGISTER TOURNAMENT
# ==========================================

    if intent == "register_tournament":
        tournaments = fetch_all_tournaments()
        if not tournaments:
            return "No tournaments are currently available."
        update_state(user_id, "awaiting_tournament")
        tournament_list = "\n".join([f"• {t[2]}" for t in tournaments])
        return f"""
    Available Tournaments
    {tournament_list}

    Please enter the tournament name.
    """

    # ==========================================
    # VIEW PROFILE
    # ==========================================

    if intent == "view_profile":
        update_state(user_id, "profile_mobile")
        return "Please provide your Mobile Number"
    # ==========================================
    # VIEW TOURNAMENTS
    # ==========================================

    if intent == "view_tournaments":
        tournaments = fetch_all_tournaments()
        if not tournaments:
            return "No tournaments are currently available."
        response = "Available Tournaments\n\n"
        for tournament in tournaments:
            response += (
                f"🏆 {tournament[2]}\n"
                f"Location: {tournament[4]}\n"
                f"Registration Deadline: {tournament[7]}\n"
                f"Entry Fee: {tournament[10]}\n\n"
                )

        return response
    
    # ==========================================
    # QUERIES RELATED TO TOURNAMENT DOCUMENTS
    # ==========================================
    if intent == "tournament_query":
        context = build_context(message, intent)
        return generate_response(
intent,
context,
message
)
    

    # ==========================================
    # DEFAULT RAG + LLM RESPONSE
    # ==========================================

    context = build_context(message, intent)
    return generate_response(intent, context, message)