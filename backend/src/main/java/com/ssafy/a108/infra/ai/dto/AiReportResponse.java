package com.ssafy.a108.infra.ai.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.util.Map;

@Getter
@Setter
@NoArgsConstructor
public class AiReportResponse {
    private String analysisMode;
    private Map<String, Object> ownerResult;
    private Map<String, Object> consumerResult;
}
