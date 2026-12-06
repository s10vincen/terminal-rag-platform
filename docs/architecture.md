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
              Neon RAG database (ragdb)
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

The same Neon project contains two separate databases: `n8n` for n8n operational state, and `ragdb` for knowledge data. They have separate owner roles. Render Free is a pilot environment only because it sleeps when idle.
