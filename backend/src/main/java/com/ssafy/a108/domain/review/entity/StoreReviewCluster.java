package com.ssafy.a108.domain.review.entity;

import com.ssafy.a108.domain.store.entity.Store;
import jakarta.persistence.Column;
import jakarta.persistence.Entity;
import jakarta.persistence.FetchType;
import jakarta.persistence.GeneratedValue;
import jakarta.persistence.GenerationType;
import jakarta.persistence.Id;
import jakarta.persistence.JoinColumn;
import jakarta.persistence.ManyToOne;
import jakarta.persistence.Table;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "store_review_cluster")
public class StoreReviewCluster {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "cluster_id")
    private Integer clusterId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "store_id", nullable = false)
    private Store store;

    @Column(name = "cluster_label", length = 100, nullable = false)
    private String clusterLabel;

    // centroid는 pgvector 타입으로 JPA 직접 쓰기 불가 → native INSERT로만 관리
    @Column(name = "centroid", columnDefinition = "vector(1536)", insertable = false, updatable = false)
    private String centroid;
}
