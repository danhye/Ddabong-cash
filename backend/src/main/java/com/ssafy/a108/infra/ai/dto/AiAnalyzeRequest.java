package com.ssafy.a108.infra.ai.dto;

import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.util.ArrayList;
import java.util.List;
import java.util.Map;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiAnalyzeRequest {
    private StoreAnalysisMode analysisMode;
    private boolean forceRecluster;
    private boolean includeEmbeddings;
    private boolean includeDebugPreview;
    private List<ReviewPayload> reviews;
    private List<ClusterPayload> clusters;
    @Builder.Default
    private List<Map<String, Object>> existingAnalyzedReviews = new ArrayList<>();

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ReviewPayload {
        private Integer reviewId;
        private String content;
    }

    @Getter
    @Builder
    @NoArgsConstructor
    @AllArgsConstructor
    public static class ClusterPayload {
        private Integer clusterId;
        private String clusterLabel;
        private List<Double> centroid;
        private Integer reviewCount;
    }
}
