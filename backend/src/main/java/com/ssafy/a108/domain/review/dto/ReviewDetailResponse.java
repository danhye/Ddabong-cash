package com.ssafy.a108.domain.review.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class ReviewDetailResponse {
    private Integer reviewId;
    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private Integer customerId;
    private String customerNickname;
    private String reviewContent;
    private Integer rating;
    private List<ImageResponse> images;
    private Integer likeCount;
    private Boolean isLiked;
    private String reviewStatus;
    private LocalDateTime createdAt;

    @Getter
    @Builder
    public static class ImageResponse {
        private Integer reviewImageId;
        private String imageUrl;
        private Integer sortOrder;
    }
}
