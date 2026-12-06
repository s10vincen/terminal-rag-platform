# Architecture

```text
Google Drive (approved QST30-G2 folder)
          |
          v
     n8n ingestion workflow
          |
          v
 PDF extraction -> cleaning -> chunking -> embeddings
          |                               |
          +-------------------------------+
                          |
                          v
              Neon RAG database (pgvector)
                          ^
                          |
Telegram user -> access allow-list -> n8n retrieval workflow
                          |
                          v
             retrieve top-k source chunks
                          |
                          v
             answer with document citations
```

The n8n operational database is separate from the RAG database. The former is connected to the n8n service; the latter stores knowledge content. Render Free is a pilot environment only because it sleeps when idle.
