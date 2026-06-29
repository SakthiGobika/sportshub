from rag.embedding_service import generate_embedding
from rag.vector_store import search_documents


def retrieve_context(
    query,
    n_results=3
):
    """
    Retrieve the most relevant documents for a user query.
    """

    query_embedding = generate_embedding(query)

    results = search_documents(
        query_embedding=query_embedding,
        n_results=n_results
    )

    return results