sessions = {}


def get_session(user_id):

    if user_id not in sessions:

        sessions[user_id] = {
            "state": None,
            "data": {}
        }

    return sessions[user_id]


def update_state(user_id, state):

    session = get_session(user_id)

    session["state"] = state


def save_data(user_id, key, value):

    session = get_session(user_id)

    session["data"][key] = value


def clear_session(user_id):

    sessions[user_id] = {
        "state": None,
        "data": {}
    }