from agent.router import handle_message

while True:

    message = input("\nYou: ")

    if message.lower() == "exit":
        break

    response = handle_message(message)

    print("\nAgent:", response)