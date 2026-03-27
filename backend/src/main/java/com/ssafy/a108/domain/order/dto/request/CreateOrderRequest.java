package com.ssafy.a108.domain.order.dto.request;

import jakarta.validation.Valid;
import jakarta.validation.constraints.NotEmpty;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.util.List;

@Getter
@NoArgsConstructor
public class CreateOrderRequest {

    @NotNull(message = "가게 ID는 필수입니다.")
    private Integer storeId;

    @NotNull(message = "리뷰 이벤트 동의 여부는 필수입니다.")
    private Boolean reviewContractAgreed;

    @NotNull(message = "가게 보상 금액은 필수입니다.")
    private Integer storeRewardAmount;

    @NotEmpty(message = "주문 메뉴는 1개 이상이어야 합니다.")
    @Valid
    private List<OrderItemRequest> orderItems;
}
