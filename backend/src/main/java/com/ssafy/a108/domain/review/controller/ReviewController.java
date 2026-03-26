package com.ssafy.a108.domain.review.controller;

import com.ssafy.a108.domain.review.dto.CreateReviewRequest;
import com.ssafy.a108.domain.review.dto.ReviewDetailResponse;
import com.ssafy.a108.domain.review.dto.ReviewLikeStatusResponse;
import com.ssafy.a108.domain.review.dto.ReviewResponse;
import com.ssafy.a108.domain.review.service.ReviewService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/reviews")
public class ReviewController {

    private final ReviewService reviewService;

    public ReviewController(ReviewService reviewService) {
        this.reviewService = reviewService;
    }

    @PostMapping
    public ResponseEntity<ApiResponse<ReviewResponse>> createReview(
            @Valid @RequestBody CreateReviewRequest request
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewResponse response = reviewService.createReview(customerId, request);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("Review created.", response));
    }

    @GetMapping("/{reviewId}")
    public ResponseEntity<ApiResponse<ReviewDetailResponse>> getReviewDetail(
            @PathVariable Integer reviewId
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewDetailResponse response = reviewService.getReviewDetail(customerId, reviewId);
        return ResponseEntity.ok(ApiResponse.success("Review fetched.", response));
    }

    @GetMapping("/{reviewId}/likes")
    public ResponseEntity<ApiResponse<ReviewLikeStatusResponse>> getReviewLikeStatus(
            @PathVariable Integer reviewId
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewLikeStatusResponse response = reviewService.getReviewLikeStatus(customerId, reviewId);
        return ResponseEntity.ok(ApiResponse.success("Like status fetched.", response));
    }
}
