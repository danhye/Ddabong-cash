package com.ssafy.a108.domain.exchange.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ExchangeResponse {
    private Integer exchangeId;
    private Integer exchangeAmount;
    private String exchangeStatus;
    private Integer remainBalance;
    private String blockchainTxHash;
    private LocalDateTime requestedAt;
    private LocalDateTime processedAt;
}
