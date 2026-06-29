from rag.retriever import retrieve_context

query = "What are the tournament rules?"

results = retrieve_context(query)

print(results)