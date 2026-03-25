package com.ssafy.a108.domain.order.dto;

import lombok.Getter;
import lombok.NoArgsConstructor;
import jakarta.validation.constraints.NotNull;

@Getter
@NoArgsConstructor
public class UpdateReviewContractRequest {
    @NotNull
    private Boolean reviewContractAgreed;
}
