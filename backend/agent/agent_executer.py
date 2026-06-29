from agent.intent_detector import detect_intent
from agent.context_builder import build_context
from agent.response_generator import generate_response

def run_agent(message):

    intent = detect_intent(message)

    context = build_context(message)

    response = generate_response(
        intent=intent,
        data=context,
        question=message
    )

    return response