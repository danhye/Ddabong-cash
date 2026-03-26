package com.ssafy.a108.domain.review.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class ReviewResponse {
    private Integer reviewId;
    private Integer orderId;
    private Integer storeId;
    private String storeName;
    private String reviewContent;
    private Integer rating;
    private String reviewStatus;
    private LocalDateTime createdAt;
    private List<ImageResponse> images;

    @Getter
    @Builder
    public static class ImageResponse {
        private Integer reviewImageId;
        private String imageUrl;
        private Integer sortOrder;
    }
}
