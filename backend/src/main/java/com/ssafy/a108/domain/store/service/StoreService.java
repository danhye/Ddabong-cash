package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.response.MenuListResponse;
import com.ssafy.a108.domain.store.dto.response.StoreDetailResponse;
import com.ssafy.a108.domain.store.dto.response.StoreListResponse;

public interface StoreService {

    // 페이지네이션 제거: page, size 파라미터 삭제
    StoreListResponse getStores(String keyword);

    StoreDetailResponse getStoreDetail(Integer storeId);

    MenuListResponse getStoreMenus(Integer storeId);

    StoreListResponse getMyStores(Integer businessId);
}
