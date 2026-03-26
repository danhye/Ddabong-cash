package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.request.MenuCreateRequest;
import com.ssafy.a108.domain.store.dto.response.MenuResponse;

public interface MenuService {

    MenuResponse createMenu(Integer userId, Integer storeId, MenuCreateRequest request);
}
