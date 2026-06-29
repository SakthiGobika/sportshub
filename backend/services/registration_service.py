from database.repositories.registration_repository import (
    get_all_registrations,
    get_registration_by_id
)


def fetch_all_registrations():

    return get_all_registrations()


from database.repositories.registration_repository import (
    get_registrations_by_mobile_and_dob
)

def fetch_user_registrations(mobile_number, date_of_birth):
    return get_registrations_by_mobile_and_dob(
        mobile_number,
        date_of_birth
    )

from database.repositories.registration_repository import (
    create_registration
)

def register_user(
    tournament_id,
    user_id,
    team_name=None
):
    return create_registration(
        tournament_id=tournament_id,
        user_id=user_id,
        team_name=team_name,
        registration_status="pending"
    )