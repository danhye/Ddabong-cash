package com.ssafy.a108.domain.wallet.controller;

import com.ssafy.a108.domain.wallet.dto.WalletBalanceResponse;
import com.ssafy.a108.domain.wallet.dto.WalletAddressResponse;
import com.ssafy.a108.domain.wallet.dto.UpdateWalletAddressRequest;
import com.ssafy.a108.domain.wallet.dto.WalletOnchainBalanceResponse;
import com.ssafy.a108.domain.wallet.service.WalletService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.PostMapping;

@RestController
@RequestMapping("/api/customers/me")
public class WalletController {

    private final WalletService walletService;

    public WalletController(WalletService walletService) {
        this.walletService = walletService;
    }

    @GetMapping("/wallet")
    public ResponseEntity<ApiResponse<WalletBalanceResponse>> getWalletBalance() {
        Integer userId = SecurityUtils.getCurrentUserId();
        WalletBalanceResponse response = walletService.getCustomerWalletBalance(userId);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("OK", response));
    }

    @GetMapping("/wallet/transactions")
    public ResponseEntity<ApiResponse<com.ssafy.a108.domain.wallet.dto.WalletTransactionHistoryResponse>> getWalletTransactions(
            @org.springframework.web.bind.annotation.RequestParam(required = false) String txType,
            @org.springframework.web.bind.annotation.RequestParam(required = false) String txDirection,
            @org.springframework.web.bind.annotation.RequestParam(defaultValue = "0") int page,
            @org.springframework.web.bind.annotation.RequestParam(defaultValue = "20") int size
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        com.ssafy.a108.domain.wallet.dto.WalletTransactionHistoryResponse response =
                walletService.getWalletTransactions(userId, txType, txDirection, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("OK", response));
    }

    @PostMapping("/wallet/address")
    public ResponseEntity<ApiResponse<WalletAddressResponse>> updateWalletAddress(
            @Valid @RequestBody UpdateWalletAddressRequest request
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        WalletAddressResponse response = walletService.updateWalletAddress(userId, request.getWalletAddress());
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("OK", response));
    }

    @GetMapping("/wallet/onchain-balance")
    public ResponseEntity<ApiResponse<WalletOnchainBalanceResponse>> getOnchainBalance() {
        Integer userId = SecurityUtils.getCurrentUserId();
        WalletOnchainBalanceResponse response = walletService.getOnchainBalance(userId);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("OK", response));
    }
}

