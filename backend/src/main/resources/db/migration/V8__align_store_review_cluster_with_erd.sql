-- Align store_review_cluster with the ERD.
-- V7 added legacy backfill columns for some environments, but the final schema
-- must only keep cluster_id/store_id/cluster_label/centroid.

ALTER TABLE IF EXISTS store_review_cluster
    DROP COLUMN IF EXISTS ai_cluster_id,
    DROP COLUMN IF EXISTS review_count,
    DROP COLUMN IF EXISTS created_at;

UPDATE store_review_cluster
SET cluster_label = 'cluster-' || cluster_id
WHERE cluster_label IS NULL OR btrim(cluster_label) = '';

ALTER TABLE IF EXISTS store_review_cluster
    ALTER COLUMN cluster_label TYPE VARCHAR(100);

ALTER TABLE IF EXISTS store_review_cluster
    ALTER COLUMN cluster_label SET NOT NULL;

DO $$
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM store_review_cluster
        WHERE centroid IS NULL
    ) THEN
        ALTER TABLE store_review_cluster
            ALTER COLUMN centroid SET NOT NULL;
    END IF;
END $$;
