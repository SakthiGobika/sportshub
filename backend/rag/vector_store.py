import chromadb

client = chromadb.PersistentClient(path="./chroma_db")

collection = client.get_or_create_collection(
    name="tournament_documents"
)


def add_document(
    document_id,
    text,
    embedding,
    metadata
):
    collection.add(
        ids=[str(document_id)],
        documents=[text],
        embeddings=[embedding],
        metadatas=[metadata]
    )


def search_documents(
    query_embedding,
    n_results=3
):
    results = collection.query(
        query_embeddings=[query_embedding],
        n_results=n_results
    )

    return results