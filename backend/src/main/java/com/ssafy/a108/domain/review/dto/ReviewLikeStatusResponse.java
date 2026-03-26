package com.ssafy.a108.domain.review.dto;

import lombok.Builder;
import lombok.Getter;

@Getter
@Builder
public class ReviewLikeStatusResponse {
    private Integer reviewId;
    private Integer likeCount;
    private Boolean isLiked;
    private Integer likerReward;
}
