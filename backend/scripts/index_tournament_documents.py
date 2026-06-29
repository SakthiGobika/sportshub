import psycopg2

from rag.embedding_service import generate_embedding
from rag.vector_store import add_document

# -----------------------------
# PostgreSQL Connection
# -----------------------------
conn = psycopg2.connect(
    host="localhost",
    database="sportshub",
    user="postgres",
    password="1234",
    port="5432"
)

cursor = conn.cursor()

# -----------------------------
# Read all tournament documents
# -----------------------------
cursor.execute("""
SELECT
document_id,
tournament_id,
document_type,
content
FROM tournament_documents
ORDER BY document_id;
""")

documents = cursor.fetchall()

print(f"\nFound {len(documents)} documents.\n")

# -----------------------------
# Index into ChromaDB
# -----------------------------
for doc in documents:

    document_id = str(doc[0])
    tournament_id = doc[1]
    document_type = doc[2]
    content = doc[3]

    embedding = generate_embedding(content)

    add_document(
        document_id=document_id,
        text=content,
        embedding=embedding,
        metadata={
            "tournament_id": tournament_id,
            "document_type": document_type
        }
    )

    print(f"Indexed document {document_id}")

    cursor.close()
    conn.close()

    print("\nFinished indexing.")