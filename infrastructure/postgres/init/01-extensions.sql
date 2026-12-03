-- Runs once when the Postgres data volume is first initialized.
-- Cluster-level setup only; application schema is managed by backend Alembic migrations.

CREATE EXTENSION IF NOT EXISTS vector;    -- pgvector: embeddings for RAG
CREATE EXTENSION IF NOT EXISTS pgcrypto;  -- gen_random_uuid() and crypto helpers
