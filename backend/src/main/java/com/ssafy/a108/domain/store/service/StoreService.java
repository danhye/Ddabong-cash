package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.response.MenuListResponse;
import com.ssafy.a108.domain.store.dto.response.StoreDetailResponse;
import com.ssafy.a108.domain.store.dto.response.StoreListResponse;

public interface StoreService {

    StoreListResponse getStores(int page, int size, String keyword);

    StoreDetailResponse getStoreDetail(Integer storeId);

    MenuListResponse getStoreMenus(Integer storeId);

    StoreListResponse getMyStores(Integer businessId);
}
