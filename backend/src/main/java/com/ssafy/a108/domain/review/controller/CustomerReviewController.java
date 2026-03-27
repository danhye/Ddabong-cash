package com.ssafy.a108.domain.review.controller;

import com.ssafy.a108.domain.review.dto.ReviewListResponse;
import com.ssafy.a108.domain.review.dto.ReviewLikeHistoryResponse;
import com.ssafy.a108.domain.review.service.ReviewService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/customers/me")
public class CustomerReviewController {

    private final ReviewService reviewService;

    public CustomerReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @GetMapping("/reviews")
    public ResponseEntity<ApiResponse<ReviewListResponse>> getMyReviews(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewListResponse response = reviewService.getMyReviews(customerId, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("내 리뷰 목록 조회에 성공했습니다.", response));

    }

    @GetMapping("/likes")
    public ResponseEntity<ApiResponse<ReviewLikeHistoryResponse>> getMyLikedReviews(
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewLikeHistoryResponse response = reviewService.getMyLikedReviews(customerId, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("좋아요한 리뷰 목록 조회에 성공했습니다.", response));

    }
}
