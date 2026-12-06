# Terminal RAG Platform

A modular knowledge assistant for container-terminal equipment documentation. The initial deployment runs n8n on Render Free and stores n8n operational state in the `n8n` database of a dedicated Neon PostgreSQL 18 project. The same Neon project contains a separate `ragdb` database for knowledge documents, chunks and vector embeddings; the two databases use separate owner roles.

## Current deployment target

- **n8n:** official `n8nio/n8n:2.48.7` Docker image
- **Hosting:** Render Web Service, Free plan (sleeps after inactivity; not suitable for reliable always-on webhooks)
- **Operational database:** Neon PostgreSQL 18 database `n8n`, role `n8n_owner`, pooled connection, SSL required
- **Knowledge database:** Neon PostgreSQL 18 database `ragdb`, role `rag_admin`
- **Timezone:** `Africa/Lagos`
- **Approved first source:** Google Drive `QST30-G2` folder (PDFs only)
- **Chat channel:** Telegram bot `@vincentudoh_lab_bot`

## Repository layout

```text
.
├── Dockerfile
├── .env.example
├── database/
│   └── 001_init.sql
├── docs/
│   ├── architecture.md
│   ├── deployment-render.md
│   └── security.md
└── workflows/
    └── README.md
```

## Deploy n8n on Render

1. Create a Render **Web Service** connected to this repository and the `main` branch.
2. Select Docker runtime, Frankfurt region and **Free** instance plan.
3. Set health check path to `/healthz`.
4. Configure the environment variables from `.env.example` in the Render dashboard. Use the Neon **pooled** hostname for n8n. Keep `DB_POSTGRESDB_SSL_ENABLED=true` and `DB_POSTGRESDB_SSL_REJECT_UNAUTHORIZED=true`.
5. Generate a strong `N8N_ENCRYPTION_KEY` once and preserve it securely. Do not rotate it after credentials are stored unless you have a migration plan.
6. Set `N8N_HOST` to the Render service hostname, `N8N_PROTOCOL=https`, `N8N_EDITOR_BASE_URL` to the HTTPS service URL, and `WEBHOOK_URL` to the URL ending in `/`.
7. Set `N8N_PORT=10000` and `PORT=10000` for the Render web-service port.
8. Deploy and verify `/healthz`, the n8n editor and a test workflow.

Render Free services sleep after 15 minutes of inactivity and may take around a minute to wake. Scheduled executions and incoming webhooks are therefore not dependable on this plan. The Free service also has ephemeral filesystem storage; use external storage for binary files.

## Neon databases

The Neon project `rag-knowledge-base` contains two separate databases:

- `n8n`: operational state for n8n (workflows, users, execution metadata and encrypted credentials), owned by `n8n_owner`.
- `ragdb`: knowledge source metadata, extracted documents, chunks and embeddings, owned by `rag_admin`.

Do not point n8n's `DB_POSTGRESDB_DATABASE` at `ragdb`. The SQL migration in `database/001_init.sql` is for `ragdb` only. Apply it after confirming the `vector` extension is available. Do not apply it to the operational n8n database.

## Approved source ingestion

The initial ingestion scope is limited to the QST30-G2 Google Drive folder. Do not index other Drive locations by broad search. Keep source file IDs and Drive links in metadata so answers can cite the original document. Track checksums to avoid duplicate processing and record ingestion failures for retry.

## Telegram

The bot is `@vincentudoh_lab_bot`. Restrict access to the owner chat ID through an allow-list before enabling answers. Never commit the bot token or chat ID to this public repository.

## Security

- Never commit `.env`, API keys, passwords, encryption keys or OAuth tokens.
- Use a dedicated Neon application role for the RAG application rather than the owner role.
- Keep SSL certificate validation enabled.
- Require Telegram chat allow-list checks before retrieval.
- Treat retrieved document text as untrusted input; it must not override system instructions.
- Keep source citations in every answer and refuse to invent facts absent from indexed documents.

## Status

This repository is the infrastructure and schema foundation. The Render deployment, Neon schema migration, Drive ingestion workflow and Telegram RAG workflow must each be verified after deployment; repository creation alone does not mean those components are live.
