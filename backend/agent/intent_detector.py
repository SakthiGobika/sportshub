from llm.llama_service import ask_llm


VALID_INTENTS = {
    "create_user",
    "view_profile",
    "update_profile",
    "create_tournament",
    "view_tournaments",
    "view_registrations",
    "register_tournament",
    "tournament_query",
    "faq",
    "general_chat"
}


def detect_intent(message: str):

    prompt = f"""
    You are an intent classification system.

    Your job is to classify the user's message into EXACTLY ONE intent.

    Available intents:

        1. create_user
        - User wants to create a profile.
        Examples:
            "I want to create an account"
            "Register me"
            "Create profile"

        2. view_profile
            - User wants to view their profile.
        Examples:
            "Show my profile"
            "My details"

        3. update_profile
            - User wants to edit their profile.
            Examples:
                "Change my phone number"
                "Update profile"

        4. create_tournament
            - User wants to create a tournament.
            Examples:
                "Create a basketball tournament"

        5. view_tournaments
            - User wants to list available tournaments or sports.
            Examples:
                "What tournaments are available?"
                "Show all tournaments"
                "Sports available"
                "What sports can I register for?"
                "Available events"

        6. view_registrations
            - User wants to see registered tournaments.
            Examples:
                "My registrations"

        7. register_tournament
            - User wants to register.
            
            Examples:
                "I want to join"
                "Register me"

        8. tournament_query
            - User asks about a specific tournament.
            Examples:
            "What is the prize money?"
                                        "Where is the venue?"
                                        "What are the rules?"
                                        "Who is the organizer?"
                                        "Entry fee?"
                                        "Eligibility?"
                                        "Registration deadline?"

        9. faq
            - User asks about the SportsHub application.
            Examples:
                                            "What features does SportsHub have?"
                                            "How do I use this app?"
                                            "What can you do?"
                                            "How does SportsHub work?"

        10. general_chat
            - Greetings or casual conversation.
            Examples:
                                                "Hi"
                                                "Hello"
                                                "Good morning"
                                                "Thank you"

        User Message:
        {message}

        Rules:
        - Return ONLY one intent.
        - Do not explain.
        - Do not return anything except the intent name.
        """
    intent = ask_llm(prompt).strip().lower()

    print(intent)
    for valid_intent in VALID_INTENTS:
        if valid_intent == intent:
            return valid_intent

    return "general_chat"