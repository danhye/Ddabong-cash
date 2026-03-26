package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class StoreReviewContractListResponse {
    private Integer storeId;
    private String storeName;
    private List<StoreReviewContractListItem> contracts;
    private long totalCount;
    private int page;
    private int size;
}
