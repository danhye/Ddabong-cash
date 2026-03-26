package com.ssafy.a108.domain.store.dto.response;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class StoreDetailResponse {
    private Integer storeId;
    private String storeName;
    private String storeImage;
    private String storeTel;
    private String storeDefaultAddress;
    private String storeDetailAddress;
    private String storeStatus;
    private String storeCategory;
    private Integer storeRewardAmount;
    private String rewardDescription;
}