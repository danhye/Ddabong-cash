package com.ssafy.a108.domain.store.controller;

import com.ssafy.a108.domain.review.dto.ReviewListResponse;
import com.ssafy.a108.domain.review.service.ReviewService;
import com.ssafy.a108.domain.store.dto.response.MenuListResponse;
import com.ssafy.a108.domain.store.dto.response.StoreDetailResponse;
import com.ssafy.a108.domain.store.dto.response.StoreListResponse;
import com.ssafy.a108.domain.store.service.StoreService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/stores")
@RequiredArgsConstructor
public class StoreController {

    private final StoreService storeService;
    private final ReviewService reviewService;

    @GetMapping
    public ResponseEntity<ApiResponse<StoreListResponse>> getStores(
            @RequestParam(required = false) String keyword,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {
        return ResponseEntity.ok(ApiResponse.success("가게 목록 조회에 성공했습니다.", storeService.getStores(page, size, keyword)));
    }

    @GetMapping("/{storeId}")
    public ResponseEntity<ApiResponse<StoreDetailResponse>> getStoreDetail(
            @PathVariable Integer storeId) {
        return ResponseEntity.ok(ApiResponse.success("가게 상세 조회에 성공했습니다.", storeService.getStoreDetail(storeId)));
    }

    @GetMapping("/{storeId}/menus")
    public ResponseEntity<ApiResponse<MenuListResponse>> getStoreMenus(
            @PathVariable Integer storeId) {
        return ResponseEntity.ok(ApiResponse.success("메뉴 목록 조회에 성공했습니다.", storeService.getStoreMenus(storeId)));
    }

    // 가게 리뷰 목록 조회
    @GetMapping("/{storeId}/reviews")
    public ResponseEntity<ApiResponse<ReviewListResponse>> getStoreReviews(
            @PathVariable Integer storeId,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size) {

        // 로그인 여부에 따라 customerId 설정
        Integer customerId = null;
        try {
            customerId = SecurityUtils.getCurrentUserId();
        } catch (Exception e) {
            // 비로그인 → customerId = null
        }

        return ResponseEntity.ok(
                ApiResponse.success("가게 리뷰 목록 조회에 성공했습니다.",
                        reviewService.getStoreReviews(storeId, customerId, page, size)));
    }
}