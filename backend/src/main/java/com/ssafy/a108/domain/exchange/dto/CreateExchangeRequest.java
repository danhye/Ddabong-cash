package com.ssafy.a108.domain.exchange.dto;

import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor
public class CreateExchangeRequest {

    @NotNull
    @Min(1)
    private Integer exchangeAmount;

    @NotNull
    private Integer accountId;
}
