package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ReviewContractOnchainResponse {
    private Integer contractId;
    private String txHash;
    private String contractAddress;
    private String txType;
    private LocalDateTime recordedAt;
}
