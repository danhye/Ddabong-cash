package com.ssafy.a108.domain.account.controller;

import com.ssafy.a108.domain.account.dto.response.PlatformTransactionResponse;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.common.response.ApiResponse;
import com.ssafy.a108.global.common.util.AesEncryptor;
import com.ssafy.a108.global.config.SsafyApiProperties;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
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
    private final WalletRepository walletRepository;
    private final AesEncryptor aesEncryptor;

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

    // 테스트용 개인키 조회 (시연 후 삭제!)
    @GetMapping("/wallet/private-key/{userId}")
    public ResponseEntity<ApiResponse<Map<String, String>>> getPrivateKey(
            @PathVariable Integer userId) {

        Wallet wallet = walletRepository
                .findByUser_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

        String decryptedKey = aesEncryptor.decrypt(
                wallet.getEncryptedPrivateKey());

        Map<String, String> data = new java.util.HashMap<>();
        data.put("walletAddress", wallet.getWalletAddress());
        data.put("privateKey", "0x" + decryptedKey);

        return ResponseEntity.ok(
                ApiResponse.success("개인키 조회 성공", data));
    }

    // 테스트용 플랫폼 계좌 입금
    @PostMapping("/deposit")
    public ResponseEntity<ApiResponse<String>> depositToPlatform(
            @RequestBody Map<String, Long> request) {

        Long amount = request.get("amount");
        ssafyApiClient.deposit(
                ssafyApiProperties.getPlatformAccountNo(),
                amount,
                "테스트 입금"
        );

        return ResponseEntity.ok(
                ApiResponse.success("입금 완료", null));
    }
}