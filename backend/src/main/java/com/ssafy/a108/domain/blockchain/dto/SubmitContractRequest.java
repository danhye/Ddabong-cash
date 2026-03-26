package com.ssafy.a108.domain.blockchain.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
public class SubmitContractRequest {

    @NotNull
    private Integer orderId;
}
