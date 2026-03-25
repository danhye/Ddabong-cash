package com.ssafy.a108.domain.order.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import jakarta.validation.constraints.NotBlank;

@Getter
@NoArgsConstructor
public class UpdateOrderStatusRequest {
    @NotBlank
    private String orderStatus;
}