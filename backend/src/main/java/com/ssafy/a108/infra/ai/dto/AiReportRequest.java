package com.ssafy.a108.infra.ai.dto;

import com.ssafy.a108.domain.store.entity.StoreAnalysisMode;
import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.util.Map;

@Getter
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class AiReportRequest {
    private StoreAnalysisMode analysisMode;
    private Map<String, Object> reportContext;
}
