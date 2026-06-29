from rag.embedding_service import generate_embedding
from rag.vector_store import add_document

from database.repositories.tournament_document_repository import (
    create_tournament_document,
    fetch_documents_by_tournament,
    fetch_document_by_type,
    update_tournament_document,
    delete_tournament_documents
)


# We will use these in the next step
# from rag.embedding_service import generate_embedding
# from rag.vector_store import add_document

def save_tournament_document(
    tournament_id,
    document_type,
    content
):

    document_id = create_tournament_document(
        tournament_id=tournament_id,
        document_type=document_type,
        content=content
    )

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

    return document_id


def save_all_tournament_documents(
    tournament_id,
    tournament_data
):
    """
    Create descriptive tournament documents for better RAG retrieval.
    """

    documents = {
        "description":
            f"Tournament Description: {tournament_data.get('description','')}",

            "rules":
                f"Tournament Rules: {tournament_data.get('rules','')}",

                "venue_information":
                    f"Venue Information: {tournament_data.get('venue_information','')}",

                    "eligibility":
                        f"Eligibility Criteria: {tournament_data.get('eligibility','')}",

                        "prize_details":
                            f"Winner Prize Details: {tournament_data.get('prize_details','')}",

                            "faq":
                                f"Tournament FAQ: {tournament_data.get('faq','')}",

                                "organizer_instructions":
                                    f"Organizer Instructions: {tournament_data.get('organizer_instructions','')}"
                                }
    document_ids = []

    for document_type, content in documents.items():
        if content.strip() and not content.endswith(":"):
            document_id = save_tournament_document(
                tournament_id=tournament_id,
                document_type=document_type,
                content=content
            )
            document_ids.append(document_id)

            return document_ids


def get_tournament_documents(
    tournament_id
):
    return fetch_documents_by_tournament(
tournament_id
)


def get_document(
    tournament_id,
    document_type
):
    return fetch_document_by_type(
tournament_id,
document_type
)


def edit_document(
    tournament_id,
    document_type,
    content
):
    update_tournament_document(
        tournament_id,
        document_type,
        content
    )


def remove_tournament_documents(
    tournament_id
):
    delete_tournament_documents(
        tournament_id
    )