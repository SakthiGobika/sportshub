from rag.embedding_service import generate_embedding
from rag.vector_store import add_document

embedding = generate_embedding(
    "Chess follows FIDE rapid rules."
)

add_document(
    document_id=1,
    text="Chess follows FIDE rapid rules.",
    embedding=embedding,
    metadata={
        "tournament_id": 1,
        "document_type": "rules"
    }
)

print("Document stored successfully.")