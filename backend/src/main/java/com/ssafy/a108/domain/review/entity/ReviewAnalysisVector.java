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

    // pgvector 타입은 JPA 직접 저장 불가. 읽기 전용으로만 유지하고 저장은 추후 native query로 구현한다.
    @Column(name = "embedding", columnDefinition = "vector(1536)", insertable = false, updatable = false)
    private String embedding;

    @Column(name = "cluster_id", nullable = false)
    private Integer clusterId;

    @Builder
    public ReviewAnalysisVector(Review review, Integer clusterId) {
        this.review = review;
        this.clusterId = clusterId;
    }

    public void updateClusterId(Integer clusterId) {
        this.clusterId = clusterId;
    }
}
