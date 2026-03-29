package com.ssafy.a108.domain.review.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class ReviewListResponse {
    private List<ReviewListItem> reviews;
    private long totalCount;
    private int page;
    private int size;

    // 좋아요 권한 관련 필드 추가
    private boolean canLike;
    private LocalDateTime likeExpiredAt;
    private Integer remainLikeQuota;
    private Integer orderId;

    @Getter
    @Builder
    public static class ReviewListItem {
        private Integer reviewId;
        private Integer orderId;
        private Integer storeId;
        private String storeName;
        private String reviewContent;
        private Integer rating;
        private Integer likeCount;
        private Boolean isLiked;
        private List<String> images;
        private String customerNickname;
        private String reviewStatus;
        private LocalDateTime createdAt;
        private List<OrderItemInfo> orderItems;
    }

    @Getter
    @Builder
    public static class OrderItemInfo { // 추가
        private Integer menuId;
        private String menuName;
        private Integer price;
        private Integer quantity;
    }
}
