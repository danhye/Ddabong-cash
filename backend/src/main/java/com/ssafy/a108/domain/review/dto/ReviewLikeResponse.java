package com.ssafy.a108.domain.review.dto;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ReviewLikeResponse {
    private Integer reviewLikeId;
    private Integer reviewId;
    private Integer orderId;
    private Integer reviewerReward;
    private Integer likerReward;
    private Integer remainLikeQuota;
    private LocalDateTime createdAt;
}
