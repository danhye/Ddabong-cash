package com.ssafy.a108.domain.blockchain.dto;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class ReviewContractListResponse {
    private List<ReviewContractListItem> contracts;
    private long totalCount;
    private int page;
    private int size;
}
