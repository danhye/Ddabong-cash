package com.ssafy.a108.domain.review.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;

@Getter
public class CreateReviewLikeRequest {

    @NotNull
    private Integer orderId;
}
