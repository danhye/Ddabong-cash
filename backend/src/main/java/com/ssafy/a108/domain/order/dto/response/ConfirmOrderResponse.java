package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
@Builder
public class ConfirmOrderResponse {
    private Integer orderId;
    private String orderStatus;
    private LocalDateTime updatedAt;
}
