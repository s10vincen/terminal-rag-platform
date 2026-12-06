# n8n workflows

Workflow exports will be added after the live n8n service is verified.

Planned workflows:

1. `drive-qst30-ingestion`: poll/list only the approved QST30-G2 folder, download PDFs, extract text, checksum, chunk, embed and upsert into Neon RAG storage.
2. `telegram-rag-chat`: receive Telegram messages, enforce the chat allow-list, embed the question, retrieve top matching chunks, generate a grounded response and include Drive source links.
3. `ingestion-health`: report failed/changed source documents and support safe retries.

Do not activate workflows until the Neon schema, model credentials and Telegram allow-list are configured and tested.
