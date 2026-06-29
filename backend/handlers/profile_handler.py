from services.user_service import (
    create_new_user
)

from services.profile_service import (
    get_profile_by_mobile_and_dob
)

from services.registration_service import (
    fetch_user_registrations
)

from memory.session_manager import (
    update_state,
    save_data,
    clear_session
)


def handle_profile_creation(
    message,
    user_id,
    session
):

    current_field = session["data"]["current_field"]

    user_data = session["data"]["user_data"]

    user_data[current_field] = message

    save_data(
        user_id,
        "user_data",
        user_data
    )

    fields = [
        "name",
        "email",
        "mobile_number",
        "date_of_birth",
        "role"
    ]

    current_index = fields.index(current_field)

    if current_index < len(fields) - 1:

        next_field = fields[current_index + 1]

        save_data(
            user_id,
            "current_field",
            next_field
        )

        return (
    f"Please provide "
    f"{next_field.replace('_', ' ').title()}"
)
    data = session["data"]["user_data"]
    update_state(
            user_id,
            "confirm_create_user"
        )
    return f"""
    Profile Summary

    ✓ Name: {data['name']}
    ✓ Email: {data['email']}
    ✓ Mobile Number: {data['mobile_number']}
    ✓ Date Of Birth: {data['date_of_birth']}
    ✓ Role: {data['role']}

    Would you like me to create this profile? (Yes/No)
    """


def handle_profile_confirmation(
    message,
    user_id,
    session
):

    if message.lower() == "yes":

        data = session["data"]["user_data"]

        created_user_id = create_new_user(
            name=data["name"],
            email=data["email"],
            mobile_number=data["mobile_number"],
            date_of_birth=data["date_of_birth"],
            role=data["role"]
        )

        clear_session(user_id)

        return f"""
    Profile Created Successfully

    ✓ User ID: {created_user_id}
    ✓ Name: {data['name']}
    ✓ Role: {data['role']}
    """

    elif message.lower() == "no":

        clear_session(user_id)

        return "Profile creation cancelled."

    return "Please reply with Yes or No."


def handle_profile_lookup(
    message,
    user_id,
    session
):

    if session["state"] == "profile_mobile":

        save_data(
            user_id,
            "profile_mobile",
            message
        )

        update_state(
            user_id,
            "profile_dob"
        )

        return "Please provide your Date Of Birth (YYYY-MM-DD)"

    if session["state"] == "profile_dob":

        mobile = session["data"]["profile_mobile"]

        dob = message

        profile = get_profile_by_mobile_and_dob(
            mobile,
            dob
        )

        if not profile:

            clear_session(user_id)

            return "No profile found."

        registrations = fetch_user_registrations(
            mobile,
            dob
        )

        if registrations:

            tournament_text = "\n".join(
                [
                    f"• {title} ({status})"
                    for title, status in registrations
                ]
            )

        else:

            tournament_text = (
                "Not Registered To Any Tournament"
            )

            clear_session(user_id)

        return f"""
        👤 Your Profile

        Name: {profile[1]}
        Email: {profile[2]}
        Mobile Number: {profile[3]}
        Date Of Birth: {profile[4]}
        Role: {profile[5]}

        Registered Tournaments:
            {tournament_text}
            """