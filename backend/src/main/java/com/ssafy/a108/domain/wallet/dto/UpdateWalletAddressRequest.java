package com.ssafy.a108.domain.wallet.dto;

import jakarta.validation.constraints.NotBlank;
import lombok.Getter;

@Getter
public class UpdateWalletAddressRequest {
    @NotBlank
    private String walletAddress;
}
