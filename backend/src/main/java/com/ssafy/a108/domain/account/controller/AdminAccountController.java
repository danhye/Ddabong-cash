package com.ssafy.a108.domain.account.controller;

import com.ssafy.a108.domain.account.dto.response.PlatformTransactionResponse;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.common.response.ApiResponse;
import com.ssafy.a108.global.config.SsafyApiProperties;
import lombok.RequiredArgsConstructor;
import org.springframework.format.annotation.DateTimeFormat;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.time.LocalDate;
import java.time.format.DateTimeFormatter;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

@RestController
@RequestMapping("/api/admin/platform")
@RequiredArgsConstructor
public class AdminAccountController {

    private final SsafyApiClient ssafyApiClient;
    private final SsafyApiProperties ssafyApiProperties;

    // 플랫폼 계좌 거래내역 조회
    @GetMapping("/transactions")
    public ResponseEntity<ApiResponse<PlatformTransactionResponse>> getTransactions(
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyyMMdd") String startDate,
            @RequestParam(required = false)
            @DateTimeFormat(pattern = "yyyyMMdd") String endDate) {

        // 날짜 미입력 시 오늘 날짜로 설정
        String today = LocalDate.now()
                .format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        String start = (startDate != null) ? startDate : today;
        String end = (endDate != null) ? endDate : today;

        List<Map<String, Object>> transactions =
                ssafyApiClient.getPlatformTransactions(start, end);

        List<PlatformTransactionResponse.TransactionInfo> txInfos =
                transactions.stream()
                        .map(tx -> PlatformTransactionResponse.TransactionInfo.builder()
                                .transactionUniqueNo(
                                        String.valueOf(tx.get("transactionUniqueNo")))
                                .transactionDate(
                                        (String) tx.get("transactionDate"))
                                .transactionTime(
                                        (String) tx.get("transactionTime"))
                                .transactionType(
                                        (String) tx.get("transactionType"))
                                .transactionTypeName(
                                        (String) tx.get("transactionTypeName"))
                                .transactionBalance(
                                        Long.parseLong(String.valueOf(
                                                tx.get("transactionBalance"))))
                                .transactionAfterBalance(
                                        Long.parseLong(String.valueOf(
                                                tx.get("transactionAfterBalance"))))
                                .transactionSummary(
                                        (String) tx.get("transactionSummary"))
                                .build())
                        .collect(Collectors.toList());

        return ResponseEntity.ok(
                ApiResponse.success("플랫폼 거래내역 조회에 성공했습니다.",
                        PlatformTransactionResponse.builder()
                                .accountNo(ssafyApiProperties.getPlatformAccountNo())
                                .totalCount((long) txInfos.size())
                                .transactions(txInfos)
                                .build()));
    }
}