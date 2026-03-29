-- Backfill AI review tables for environments where older Flyway versions were
-- marked as applied before the pgvector DDL was added to the migration files.

CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE IF NOT EXISTS review_analysis_vector (
    review_id   INTEGER         NOT NULL,
    embedding   vector(1536),
    cluster_id  INTEGER         NOT NULL DEFAULT -1,
    CONSTRAINT pk_review_analysis_vector PRIMARY KEY (review_id),
    CONSTRAINT fk_reviews_to_review_analysis_vector
        FOREIGN KEY (review_id) REFERENCES reviews (review_id)
);

ALTER TABLE review_analysis_vector
    ADD COLUMN IF NOT EXISTS review_id INTEGER;

ALTER TABLE review_analysis_vector
    ADD COLUMN IF NOT EXISTS embedding vector(1536);

ALTER TABLE review_analysis_vector
    ADD COLUMN IF NOT EXISTS cluster_id INTEGER DEFAULT -1;

UPDATE review_analysis_vector
SET cluster_id = -1
WHERE cluster_id IS NULL;

ALTER TABLE review_analysis_vector
    ALTER COLUMN cluster_id SET DEFAULT -1;

ALTER TABLE review_analysis_vector
    ALTER COLUMN cluster_id SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'review_analysis_vector'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE review_analysis_vector
            ADD CONSTRAINT pk_review_analysis_vector PRIMARY KEY (review_id);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'review_analysis_vector'::regclass
          AND contype = 'f'
          AND confrelid = 'reviews'::regclass
    ) THEN
        ALTER TABLE review_analysis_vector
            ADD CONSTRAINT fk_reviews_to_review_analysis_vector
                FOREIGN KEY (review_id) REFERENCES reviews (review_id);
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS store_review_cluster (
    cluster_id      SERIAL          NOT NULL,
    store_id        INTEGER         NOT NULL,
    ai_cluster_id   INTEGER         NOT NULL,
    cluster_label   VARCHAR(200),
    centroid        vector(1536),
    review_count    INTEGER         NOT NULL DEFAULT 0,
    created_at      TIMESTAMP       NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT pk_store_review_cluster PRIMARY KEY (cluster_id),
    CONSTRAINT fk_stores_to_store_review_cluster
        FOREIGN KEY (store_id) REFERENCES stores (store_id)
);

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS store_id INTEGER;

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS ai_cluster_id INTEGER;

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS cluster_label VARCHAR(200);

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS centroid vector(1536);

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS review_count INTEGER DEFAULT 0;

ALTER TABLE store_review_cluster
    ADD COLUMN IF NOT EXISTS created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP;

UPDATE store_review_cluster
SET review_count = 0
WHERE review_count IS NULL;

UPDATE store_review_cluster
SET created_at = CURRENT_TIMESTAMP
WHERE created_at IS NULL;

ALTER TABLE store_review_cluster
    ALTER COLUMN review_count SET DEFAULT 0;

ALTER TABLE store_review_cluster
    ALTER COLUMN review_count SET NOT NULL;

ALTER TABLE store_review_cluster
    ALTER COLUMN created_at SET DEFAULT CURRENT_TIMESTAMP;

ALTER TABLE store_review_cluster
    ALTER COLUMN created_at SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'store_review_cluster'::regclass
          AND contype = 'p'
    ) THEN
        ALTER TABLE store_review_cluster
            ADD CONSTRAINT pk_store_review_cluster PRIMARY KEY (cluster_id);
    END IF;
END $$;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM pg_constraint
        WHERE conrelid = 'store_review_cluster'::regclass
          AND contype = 'f'
          AND confrelid = 'stores'::regclass
    ) THEN
        ALTER TABLE store_review_cluster
            ADD CONSTRAINT fk_stores_to_store_review_cluster
                FOREIGN KEY (store_id) REFERENCES stores (store_id);
    END IF;
END $$;
