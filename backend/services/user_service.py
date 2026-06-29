from database.repositories.user_repository import (
    get_all_users,
    get_user_by_id
)
from database.repositories.user_repository import get_user_by_mobile


def fetch_user_by_mobile(mobile_number):
    return get_user_by_mobile(mobile_number)


def fetch_all_users():

    return get_all_users()


def fetch_user(user_id):

    return get_user_by_id(user_id)
from database.repositories.user_repository import create_user


def create_new_user(**data):

    return create_user(
        name=data["name"],
        email=data["email"],
        mobile_number=data["mobile_number"],
        date_of_birth=data["date_of_birth"],
        role=data["role"]
    )