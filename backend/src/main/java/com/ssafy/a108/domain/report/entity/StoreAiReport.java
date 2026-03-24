package com.ssafy.a108.domain.report.entity;

import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import org.hibernate.annotations.JdbcTypeCode;
import org.hibernate.type.SqlTypes;

import java.time.LocalDateTime;
import java.util.Map;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "store_ai_report")
public class StoreAiReport {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "report_id")
    private Integer reportId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "store_id", nullable = false)
    private Store store;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "consumer_report", nullable = false, columnDefinition = "jsonb")
    private Map<String, Object> consumerReport;

    @JdbcTypeCode(SqlTypes.JSON)
    @Column(name = "owner_report", nullable = false, columnDefinition = "jsonb")
    private Map<String, Object> ownerReport;

    @Column(name = "analysis_mode", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private StoreAnalysisMode analysisMode;

    @Column(name = "review_count", nullable = false)
    private Integer reviewCount;

    @Column(name = "last_analyzed_review_id", nullable = false)
    private Integer lastAnalyzedReviewId;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public StoreAiReport(Store store, StoreAnalysisMode analysisMode,
                         Integer reviewCount, Integer lastAnalyzedReviewId) {
        this.store = store;
        this.analysisMode = analysisMode;
        this.reviewCount = reviewCount;
        this.lastAnalyzedReviewId = lastAnalyzedReviewId;
        this.consumerReport = Map.of();
        this.ownerReport = Map.of();
        this.createdAt = LocalDateTime.now();
    }

    public void updateReports(Map<String, Object> consumerReport,
                              Map<String, Object> ownerReport) {
        this.consumerReport = consumerReport;
        this.ownerReport = ownerReport;
    }
}