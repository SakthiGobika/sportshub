from rag.retriever import retrieve_context


def build_context(message, intent):
    """
    Build context for the LLM using RAG retrieval.
    """

    context_parts = []

    # Include detected intent
    context_parts.append(f"Intent: {intent}")

    try:
        # Retrieve relevant documents from ChromaDB
        rag_results = retrieve_context(message)

        documents = rag_results.get("documents", [])

        if documents and len(documents) > 0:
            retrieved_docs = documents[0]

            if retrieved_docs:
                rag_context = "\n\n".join(retrieved_docs)

                context_parts.append(
                    f"""Relevant Tournament Information:

                        {rag_context}
                        """
                    )
            else:
                context_parts.append(
                    "No relevant tournament information was found."
                )

        else:
            context_parts.append(
                "No relevant tournament information was found."
            )

    except Exception as e:
        print(f"RAG retrieval failed: {e}")

        context_parts.append(
            "Tournament information could not be retrieved."
        )

    return "\n\n".join(context_parts)