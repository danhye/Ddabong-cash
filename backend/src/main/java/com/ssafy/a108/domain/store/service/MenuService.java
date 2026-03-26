package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.request.MenuCreateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuStatusUpdateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuUpdateRequest;
import com.ssafy.a108.domain.store.dto.response.MenuResponse;

import java.util.List;

public interface MenuService {

    MenuResponse createMenu(Integer userId, Integer storeId, MenuCreateRequest request);

    List<MenuResponse> getMenus(Integer userId, Integer storeId, String status);

    MenuResponse getMenu(Integer userId, Integer storeId, Integer menuId);

    MenuResponse updateMenu(Integer userId, Integer storeId, Integer menuId, MenuUpdateRequest request);

    MenuResponse updateMenuStatus(Integer userId, Integer storeId, Integer menuId, MenuStatusUpdateRequest request);
}
