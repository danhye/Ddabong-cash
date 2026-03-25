package com.ssafy.a108.domain.store.controller;

import com.ssafy.a108.domain.store.dto.MenuListResponse;
import com.ssafy.a108.domain.store.dto.StoreDetailResponse;
import com.ssafy.a108.domain.store.dto.StoreListResponse;
import com.ssafy.a108.domain.store.service.StoreService;
import com.ssafy.a108.global.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/stores")
@RequiredArgsConstructor
public class StoreController {

    private final StoreService storeService;

    @GetMapping
    public ResponseEntity<ApiResponse<StoreListResponse>> getStores(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(ApiResponse.success("Success", storeService.getStores(page, size)));
    }

    @GetMapping("/{storeId}")
    public ResponseEntity<ApiResponse<StoreDetailResponse>> getStoreDetail(
            @PathVariable Integer storeId) {
        return ResponseEntity.ok(ApiResponse.success("Success", storeService.getStoreDetail(storeId)));
    }

    @GetMapping("/{storeId}/menus")
    public ResponseEntity<ApiResponse<MenuListResponse>> getStoreMenus(
            @PathVariable Integer storeId) {
        return ResponseEntity.ok(ApiResponse.success("Success", storeService.getStoreMenus(storeId)));
    }
}