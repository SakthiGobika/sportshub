from database.repositories.tournament_repository import (
    get_all_tournaments,
    get_tournament_by_id
)


def fetch_all_tournaments():

    return get_all_tournaments()


def fetch_tournament(tournament_id):

    return get_tournament_by_id(tournament_id)

from database.repositories.tournament_repository import (
    get_tournament_by_name
)

def fetch_tournament_by_name(title):

    return get_tournament_by_name(title)

from database.repositories.tournament_repository import create_tournament


def create_new_tournament(**data):

    return create_tournament(
        host_id=data["host_id"],
        title=data["title"],
        sport=data["sport"],
        location=data["location"],
        start_date=data["start_date"],
        end_date=data["end_date"],
        registration_deadline=data["registration_deadline"],
        tournament_type=data["tournament_type"],
        max_teams=int(data["max_teams"]),
        entry_fee=float(data["entry_fee"]),
        participation_mode=data["participation_mode"]
    )