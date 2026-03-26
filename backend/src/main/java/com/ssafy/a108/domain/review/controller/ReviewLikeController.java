package com.ssafy.a108.domain.review.controller;

import com.ssafy.a108.domain.review.dto.CreateReviewLikeRequest;
import com.ssafy.a108.domain.review.dto.ReviewLikeResponse;
import com.ssafy.a108.domain.review.service.ReviewLikeService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestHeader;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/reviews")
public class ReviewLikeController {

    private final ReviewLikeService reviewLikeService;

    public ReviewLikeController(ReviewLikeService reviewLikeService) {
        this.reviewLikeService = reviewLikeService;
    }

    @PostMapping("/{reviewId}/likes")
    public ResponseEntity<ApiResponse<ReviewLikeResponse>> createReviewLike(
            @PathVariable Integer reviewId,
            @RequestHeader("Idempotency-Key") String idempotencyKey,
            @Valid @RequestBody CreateReviewLikeRequest request
    ) {
        Integer customerId = SecurityUtils.getCurrentUserId();
        ReviewLikeResponse response = reviewLikeService.createReviewLike(
                customerId, reviewId, request.getOrderId(), idempotencyKey
        );
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("Like created.", response));
    }
}

