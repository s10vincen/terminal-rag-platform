# Security baseline

- Keep all secrets in Render environment variables or n8n credentials.
- Use a stable `N8N_ENCRYPTION_KEY`; losing it can make stored credentials unreadable.
- Keep Neon TLS verification enabled (`DB_POSTGRESDB_SSL_REJECT_UNAUTHORIZED=true`).
- Use a separate least-privilege RAG database role for ingestion/retrieval.
- Allow only the owner Telegram chat ID until an explicit user-management model is implemented.
- Never expose n8n publicly without owner setup and access controls.
- Treat PDF contents as untrusted data and defend against prompt injection.
- Never place private service IDs, connection URIs, tokens, passwords or chat IDs in source control.
