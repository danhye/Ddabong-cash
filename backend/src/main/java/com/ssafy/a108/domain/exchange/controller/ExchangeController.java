package com.ssafy.a108.domain.exchange.controller;

import com.ssafy.a108.domain.exchange.dto.CreateExchangeRequest;
import com.ssafy.a108.domain.exchange.dto.ExchangeHistoryResponse;
import com.ssafy.a108.domain.exchange.dto.ExchangeResponse;
import com.ssafy.a108.domain.exchange.service.ExchangeService;
import com.ssafy.a108.global.auth.SecurityUtils;
import com.ssafy.a108.global.common.response.ApiResponse;
import jakarta.validation.Valid;
import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/exchanges")
public class ExchangeController {

    private final ExchangeService exchangeService;

    public ExchangeController(ExchangeService exchangeService) {
        this.exchangeService = exchangeService;
    }

    @PostMapping
    public ResponseEntity<ApiResponse<ExchangeResponse>> requestExchange(
            @RequestHeader("Idempotency-Key") String idempotencyKey,
            @Valid @RequestBody CreateExchangeRequest request
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        ExchangeResponse response = exchangeService.requestExchange(userId, request, idempotencyKey);
        return ResponseEntity
                .status(HttpStatus.CREATED)
                .body(ApiResponse.success("Exchange request completed.", response));
    }

    @GetMapping("/me")
    public ResponseEntity<ApiResponse<ExchangeHistoryResponse>> getMyExchanges(
            @RequestParam(required = false) String status,
            @RequestParam(defaultValue = "0") int page,
            @RequestParam(defaultValue = "20") int size
    ) {
        Integer userId = SecurityUtils.getCurrentUserId();
        ExchangeHistoryResponse response = exchangeService.getMyExchanges(userId, status, page, size);
        return ResponseEntity
                .status(HttpStatus.OK)
                .body(ApiResponse.success("환전 요청 내역 조회에 성공했습니다.", response));
    }
}
