from rag.retriever import retrieve_context as rag_retrieve_context


def retrieve_context(query):
    """
    Retrieve relevant tournament documents from ChromaDB.
    """

    context = rag_retrieve_context(query)

    print("RAG Context:", context)

    return context