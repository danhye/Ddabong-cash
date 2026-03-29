package com.ssafy.a108.infra.ai;

import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeRequest;
import com.ssafy.a108.infra.ai.dto.AiAnalyzeResponse;
import com.ssafy.a108.infra.ai.dto.AiReportRequest;
import com.ssafy.a108.infra.ai.dto.AiReportResponse;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;
import org.springframework.web.client.RestClientException;

@Component
public class AiFastApiClient {

    private final RestClient aiRestClient;

    public AiFastApiClient(@Qualifier("aiRestClient") RestClient aiRestClient) {
        this.aiRestClient = aiRestClient;
    }

    public AiAnalyzeResponse analyze(Integer storeId, AiAnalyzeRequest request) {
        try {
            // FastAPI 분석 API를 동기 호출한다.
            AiAnalyzeResponse response = aiRestClient.post()
                    .uri("/api/ai/stores/{storeId}/analyze", storeId)
                    .body(request)
                    .retrieve()
                    .body(AiAnalyzeResponse.class);
            if (response == null) {
                throw new BusinessException(ErrorCode.ANALYSIS_NOT_FOUND, "AI analysis response is empty.");
            }
            return response;
        } catch (RestClientException e) {
            throw new BusinessException(ErrorCode.INTERNAL_SERVER_ERROR, "AI analyze request failed.");
        }
    }

    public AiReportResponse generateReport(Integer storeId, AiReportRequest request) {
        try {
            // 클러스터링 결과의 reportContext를 다시 AI에 보내 보고서를 생성한다.
            AiReportResponse response = aiRestClient.post()
                    .uri("/api/ai/stores/{storeId}/report", storeId)
                    .body(request)
                    .retrieve()
                    .body(AiReportResponse.class);
            if (response == null) {
                throw new BusinessException(ErrorCode.REPORT_NOT_FOUND, "AI report response is empty.");
            }
            return response;
        } catch (RestClientException e) {
            throw new BusinessException(ErrorCode.INTERNAL_SERVER_ERROR, "AI report request failed.");
        }
    }
}
