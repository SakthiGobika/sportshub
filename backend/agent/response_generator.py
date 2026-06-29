from llm.llama_service import ask_llm


def generate_response(intent, context, question):
    """
    Generate a response using the retrieved RAG context.
    """
    prompt = f"""
You are SportsHub AI Assistant.

You must answer ONLY from the retrieved context.

Context:
    {context}

    User Question:
        {question}

        Instructions:

            - Read the context carefully.
            - Answer ONLY what the user asked.
            - Do not add explanations unless the user explicitly asks.
            - If the answer is a number, return ONLY the number.
            - If the answer is a date, return ONLY the date.
            - If the answer is a location, return ONLY the location.
            - If the answer is a person's name, return ONLY the name.
            - If the answer is Yes or No, return ONLY Yes or No.
            - If the context does not contain the answer, reply:
                "I couldn't find that information."
                - Never make up information.
                """
    return ask_llm(prompt)