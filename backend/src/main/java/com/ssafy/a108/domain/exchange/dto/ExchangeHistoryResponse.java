package com.ssafy.a108.domain.exchange.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class ExchangeHistoryResponse {
    private List<ExchangeHistoryItem> exchanges;
    private long totalCount;
    private int page;
    private int size;

    @Getter
    @Builder
    public static class ExchangeHistoryItem {
        private Integer exchangeId;
        private Integer exchangeAmount;
        private String exchangeStatus;
        private String bankCode;
        private String accountNumber;
        private String failReason;
        private LocalDateTime requestedAt;
        private LocalDateTime processedAt;
    }
}
