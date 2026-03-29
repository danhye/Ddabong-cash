package com.ssafy.a108.infra.ai.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.List;
import java.util.Map;

@Getter
@Setter
@NoArgsConstructor
public class AiAnalyzeResponse {
    private String analysisMode;
    private List<VectorDataItem> vectorData;
    private List<ClusterDataItem> clusterData;
    private Map<String, Object> reportContext;
    private Map<String, Object> ownerResult;
    private Map<String, Object> consumerResult;
    private Map<String, Object> clusteringMeta;
    private Map<String, Object> debug;
    private List<Map<String, Object>> reviewDetails;

    @Getter
    @Setter
    @NoArgsConstructor
    public static class VectorDataItem {
        private Integer reviewId;
        private List<Double> embedding;
        private Integer clusterId;
        private List<Integer> clusterIds;
    }

    @Getter
    @Setter
    @NoArgsConstructor
    public static class ClusterDataItem {
        private Integer clusterId;
        private String clusterLabel;
        private List<Double> centroid;
        private Integer reviewCount;
    }
}
