-- Terminal RAG knowledge base schema. Apply to the dedicated ragdb database.
-- Embedding dimension 384 matches sentence-transformers/all-MiniLM-L6-v2.
CREATE EXTENSION IF NOT EXISTS vector;
CREATE EXTENSION IF NOT EXISTS pgcrypto;

CREATE SCHEMA IF NOT EXISTS rag;

CREATE TABLE IF NOT EXISTS rag.sources (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  provider TEXT NOT NULL,
  external_id TEXT NOT NULL,
  name TEXT NOT NULL,
  mime_type TEXT,
  source_url TEXT,
  modified_at TIMESTAMPTZ,
  checksum TEXT,
  status TEXT NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','processing','indexed','failed','deleted')),
  error_message TEXT,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  updated_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(provider, external_id)
);

CREATE TABLE IF NOT EXISTS rag.documents (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  source_id UUID NOT NULL REFERENCES rag.sources(id) ON DELETE CASCADE,
  title TEXT NOT NULL,
  page_count INTEGER,
  extracted_text_sha256 TEXT,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(source_id)
);

CREATE TABLE IF NOT EXISTS rag.chunks (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  document_id UUID NOT NULL REFERENCES rag.documents(id) ON DELETE CASCADE,
  chunk_index INTEGER NOT NULL,
  content TEXT NOT NULL,
  page_number INTEGER,
  token_count INTEGER,
  metadata JSONB NOT NULL DEFAULT '{}'::jsonb,
  embedding VECTOR(384),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(document_id, chunk_index)
);

CREATE INDEX IF NOT EXISTS idx_rag_sources_provider_external
  ON rag.sources(provider, external_id);
CREATE INDEX IF NOT EXISTS idx_rag_sources_status
  ON rag.sources(status);
CREATE INDEX IF NOT EXISTS idx_rag_documents_source
  ON rag.documents(source_id);
CREATE INDEX IF NOT EXISTS idx_rag_chunks_document
  ON rag.chunks(document_id, chunk_index);
CREATE INDEX IF NOT EXISTS idx_rag_chunks_metadata
  ON rag.chunks USING GIN(metadata);
CREATE INDEX IF NOT EXISTS idx_rag_chunks_embedding_hnsw
  ON rag.chunks USING hnsw (embedding vector_cosine_ops)
  WHERE embedding IS NOT NULL;

CREATE OR REPLACE FUNCTION rag.match_chunks(
  query_embedding VECTOR(384),
  match_count INTEGER DEFAULT 5,
  filter JSONB DEFAULT '{}'::jsonb
)
RETURNS TABLE (
  chunk_id UUID,
  document_id UUID,
  content TEXT,
  metadata JSONB,
  similarity DOUBLE PRECISION
)
LANGUAGE SQL STABLE
AS $$
  SELECT c.id, c.document_id, c.content, c.metadata,
         1 - (c.embedding <=> query_embedding) AS similarity
  FROM rag.chunks c
  WHERE c.embedding IS NOT NULL
    AND c.metadata @> filter
  ORDER BY c.embedding <=> query_embedding
  LIMIT GREATEST(match_count, 1);
$$;
