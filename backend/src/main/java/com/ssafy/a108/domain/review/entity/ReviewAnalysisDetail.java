package com.ssafy.a108.domain.review.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.util.Map;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "review_analysis_detail")
public class ReviewAnalysisDetail {

    @Id
    @Column(name = "review_id")
    private Integer reviewId;

    @MapsId
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_id")
    private Review review;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "result", nullable = false, columnDefinition = "jsonb")
    private Map<String, Object> result;

    @Builder
    public ReviewAnalysisDetail(Review review, Map<String, Object> result) {
        this.review = review;
        this.result = result;
    }
}