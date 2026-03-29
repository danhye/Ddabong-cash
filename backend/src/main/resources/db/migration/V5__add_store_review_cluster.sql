-- store_review_cluster: HDBSCAN 클러스터링 결과 저장 (클러스터 중심 벡터 포함)
CREATE TABLE store_review_cluster (
    cluster_id      SERIAL          NOT NULL,
    store_id        INTEGER         NOT NULL,
    cluster_label   VARCHAR(100)    NOT NULL,
    centroid        vector(1536)    NOT NULL,
    CONSTRAINT PK_STORE_REVIEW_CLUSTER PRIMARY KEY (cluster_id),
    CONSTRAINT FK_STORES_TO_STORE_REVIEW_CLUSTER
        FOREIGN KEY (store_id) REFERENCES stores (store_id)
);

COMMENT ON COLUMN store_review_cluster.cluster_label IS 'LLM이 요약한 클러스터 대표 레이블';
COMMENT ON COLUMN store_review_cluster.centroid       IS '클러스터 중심 임베딩 벡터 (text-embedding-3-large 1536차원)';
