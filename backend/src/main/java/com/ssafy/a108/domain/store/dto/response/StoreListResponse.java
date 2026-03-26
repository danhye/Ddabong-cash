package com.ssafy.a108.domain.store.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class StoreListResponse {
    private List<StoreInfo> stores;
    private long totalCount;
    private int page;
    private int size;

    @Getter
    @Builder
    public static class StoreInfo {
        private Integer storeId;
        private String storeName;
        private String storeImage;
        private String storeDefaultAddress;
        private String storeStatus;
        private String storeCategory;
        private Integer storeRewardAmount;
        private String rewardDescription;
    }
}