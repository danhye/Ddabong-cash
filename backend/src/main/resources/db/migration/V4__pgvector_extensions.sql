-- pgvector ext
CREATE EXTENSION IF NOT EXISTS vector;

CREATE TABLE review_analysis_vector (
                                        review_id   INTEGER         NOT NULL,
                                        embedding   vector(1536),
                                        cluster_id  INTEGER         NOT NULL    DEFAULT -1,
                                        CONSTRAINT PK_REVIEW_ANALYSIS_VECTOR PRIMARY KEY (review_id),
                                        CONSTRAINT FK_REVIEWS_TO_REVIEW_ANALYSIS_VECTOR
                                            FOREIGN KEY (review_id) REFERENCES reviews (review_id)
);