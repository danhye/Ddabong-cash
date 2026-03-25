package com.ssafy.a108.domain.review.entity;

import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.MapsId;
import jakarta.persistence.OneToOne;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "review_analysis_vector")
public class ReviewAnalysisVector {

    @Id
    @Column(name = "review_id")
    private Integer reviewId;

    @MapsId
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_id")
    private Review review;

    // 임베딩 저장은 추후 pgvector 연동 전까지 nullable로 둔다.
    @Column(name = "embedding", columnDefinition = "vector(1536)", insertable = false, updatable = false)
    private String embedding;

    @Column(name = "cluster_id", nullable = false)
    private Integer clusterId;

    @Builder
    public ReviewAnalysisVector(Review review, String embedding, Integer clusterId) {
        this.review = review;
        this.embedding = embedding;
        this.clusterId = clusterId;
    }
}
