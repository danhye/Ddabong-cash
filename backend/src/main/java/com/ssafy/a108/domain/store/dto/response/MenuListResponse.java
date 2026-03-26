package com.ssafy.a108.domain.store.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class MenuListResponse {
    private Integer storeId;
    private String storeName;
    private Integer storeRewardAmount;
    private List<MenuInfo> menus;

    @Getter
    @Builder
    public static class MenuInfo {
        private Integer menuId;
        private String menuName;
        private String menuImage;
        private Integer price;
        private String menuStatus;
    }
}