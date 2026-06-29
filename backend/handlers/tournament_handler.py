from services.tournament_service import (
    create_new_tournament
)
from services.tournament_document_service import (
    save_all_tournament_documents
)
from memory.session_manager import (
    update_state,
    save_data,
    clear_session
)


def handle_tournament_creation(
    message,
    user_id,
    session
):
    current_field = session["data"]["current_field"]

    tournament_data = session["data"]["tournament_data"]

    tournament_data[current_field] = message

    save_data(
        user_id,
        "tournament_data",
        tournament_data
    )
    fields = [
    "title",
    "sport",
    "location",
    "start_date",
    "end_date",
    "registration_deadline",
    "tournament_type",
    "max_teams",
    "entry_fee",
    "participation_mode",

    "description",
    "rules",
    "venue_information",
    "eligibility",
    "prize_details",
    "faq",
    "organizer_instructions"
]
    field_prompts = {
    "title": "Please provide Tournament Title",
    "sport": "Please provide Sport",
    "location": "Please provide Location",
    "start_date": "Please provide Start Date (YYYY-MM-DD)",
    "end_date": "Please provide End Date (YYYY-MM-DD)",
    "registration_deadline": "Please provide Registration Deadline (YYYY-MM-DD)",
    "tournament_type": "Please provide Tournament Type",
    "max_teams": "Please provide Maximum Teams",
    "entry_fee": "Please provide Entry Fee",
    "participation_mode": "Please provide Participation Mode (Individual/Team)",
    "description": "Please provide Tournament Description",
    "rules": "Please provide Tournament Rules",
    "venue_information": "Please provide Venue Information",
    "eligibility": "Please provide Eligibility Criteria",
    "prize_details": "Please provide Prize Details",
    "faq": "Please provide Frequently Asked Questions",
    "organizer_instructions": "Please provide Organizer Instructions"
}

    current_index = fields.index(current_field)

    if current_index < len(fields) - 1:
        

        next_field = fields[current_index + 1]

        save_data(
            user_id,
            "current_field",
            next_field
        )
        return field_prompts[next_field]
    data = session["data"]["tournament_data"]
    update_state(
    user_id,
    "confirm_create_tournament"
)
    return f"""
    Tournament Details Summary

    ✓ Tournament Title: {data['title']}
    ✓ Sport: {data['sport']}
    ✓ Location: {data['location']}
    ✓ Start Date: {data['start_date']}
    ✓ End Date: {data['end_date']}
    ✓ Registration Deadline: {data['registration_deadline']}
    ✓ Tournament Type: {data['tournament_type']}
    ✓ Maximum Teams: {data['max_teams']}
    ✓ Entry Fee: ₹{data['entry_fee']}
    ✓ Participation Mode: {data['participation_mode']}
    ✓ Description:{data['description']}
    ✓ Rules:{data['rules']}
    ✓ Venue Information:{data['venue_information']}
    ✓ Eligibility:{data['eligibility']}
    ✓ Prize Details:{data['prize_details']}
    ✓ FAQ:{data['faq']}
    ✓ Organizer Instructions:{data['organizer_instructions']}

    Would you like me to create this tournament? (Yes/No)
    """


def handle_tournament_confirmation(
    message,
    user_id,
    session
):

    if message.lower() == "yes":

        data = session["data"]["tournament_data"]
        tournament_id = create_new_tournament(
    host_id=user_id,
    title=data["title"],
    sport=data["sport"],
    location=data["location"],
    start_date=data["start_date"],
    end_date=data["end_date"],
    registration_deadline=data["registration_deadline"],
    tournament_type=data["tournament_type"],
    max_teams=data["max_teams"],
    entry_fee=data["entry_fee"],
    participation_mode=data["participation_mode"]
)
        
        save_all_tournament_documents(
    tournament_id,
    data
)

        clear_session(user_id)

        return f"""
    Tournament Created Successfully

    ✓ Tournament ID: {tournament_id}
    """

    elif message.lower() == "no":

        clear_session(user_id)

        return "Tournament creation cancelled."

    return "Please reply with Yes or No."


def start_tournament_creation(user_id):

    update_state(
        user_id,
        "create_tournament"
    )

    save_data(
        user_id,
        "current_field",
        "title"
    )

    save_data(
        user_id,
        "tournament_data",
        {}
    )

    return """
Tournament Creation

Please provide Tournament Title.
"""