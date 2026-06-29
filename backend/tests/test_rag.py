from rag.retriever import retrieve_context

query = input("Enter your question: ")

results = retrieve_context(query)

print("\nRetrieved Context:")
print(results)