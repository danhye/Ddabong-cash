package com.ssafy.a108.domain.account.controller;

import com.ssafy.a108.domain.account.dto.request.AccountAuthConfirmRequest;
import com.ssafy.a108.domain.account.dto.request.AccountAuthRequest;
import com.ssafy.a108.domain.account.dto.response.AccountAuthResponse;
import com.ssafy.a108.domain.account.dto.response.AccountBalanceResponse;
import com.ssafy.a108.domain.account.dto.response.AccountResponse;
import com.ssafy.a108.domain.account.dto.response.AccountTransactionResponse;
import com.ssafy.a108.domain.account.service.AccountService;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/customers")
@RequiredArgsConstructor
public class CustomerAccountController {

    private final AccountService accountService;

    // 1원 인증 요청
    @PostMapping("/me/account/auth")
    public ResponseEntity<ApiResponse<AccountAuthResponse>> requestAuth(
            HttpServletRequest request,
            @Valid @RequestBody AccountAuthRequest authRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        AccountAuthResponse response = accountService.requestAuth(userId, authRequest);
        return ResponseEntity
                .ok(ApiResponse.success("1원 인증 요청이 완료되었습니다.", response));
    }

    // 1원 인증 확인 + 계좌 등록
    @PostMapping("/me/account")
    public ResponseEntity<ApiResponse<AccountResponse>> confirmAuth(
            HttpServletRequest request,
            @Valid @RequestBody AccountAuthConfirmRequest confirmRequest) {

        Integer userId = (Integer) request.getAttribute("userId");
        AccountResponse response = accountService.confirmAuth(
                userId, confirmRequest);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("계좌가 등록되었습니다.", response));
    }

    // 계좌 조회
    @GetMapping("/me/account")
    public ResponseEntity<ApiResponse<AccountResponse>> getAccount(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        AccountResponse response = accountService.getAccount(userId);
        return ResponseEntity
                .ok(ApiResponse.success("계좌 조회에 성공했습니다.", response));
    }

    // 소비자 계좌 잔액 조회
    @GetMapping("/me/account/balance")
    public ResponseEntity<ApiResponse<AccountBalanceResponse>> getAccountBalance(
            HttpServletRequest request) {

        Integer userId = (Integer) request.getAttribute("userId");
        return ResponseEntity.ok(
                ApiResponse.success("계좌 잔액 조회에 성공했습니다.",
                        accountService.getAccountBalance(userId)));
    }

    // 소비자 계좌 거래내역 조회
    @GetMapping("/me/account/transactions")
    public ResponseEntity<ApiResponse<AccountTransactionResponse>> getAccountTransactions(
            HttpServletRequest request,
            @RequestParam(required = false) String startDate,
            @RequestParam(required = false) String endDate) {

        Integer userId = (Integer) request.getAttribute("userId");
        return ResponseEntity.ok(
                ApiResponse.success("계좌 거래내역 조회에 성공했습니다.",
                        accountService.getAccountTransactions(
                                userId, startDate, endDate)));
    }
}