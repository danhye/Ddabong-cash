package com.ssafy.a108.domain.review.dto;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;
import java.util.List;

@Getter
@Builder
public class ReviewLikeHistoryResponse {
    private List<ReviewLikeHistoryItem> reviews;
    private long totalCount;
    private int page;
    private int size;

    @Getter
    @AllArgsConstructor
    @Builder
    public static class ReviewLikeHistoryItem {
        private Integer reviewLikeId;
        private Integer reviewId;
        private String storeName;
        private String reviewContent;
        private Integer likerReward;
        private LocalDateTime likedAt;
    }
}
