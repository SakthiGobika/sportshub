from rag.embedding_service import generate_embedding

embedding = generate_embedding(
    "Chess tournament follows FIDE rules."
)

print("Embedding length:", len(embedding))
print("First 10 values:", embedding[:10])