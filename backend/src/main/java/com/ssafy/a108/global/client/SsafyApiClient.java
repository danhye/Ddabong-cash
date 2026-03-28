package com.ssafy.a108.global.client;

import com.ssafy.a108.global.config.SsafyApiProperties;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Component;
import org.springframework.web.client.RestClient;

import java.time.LocalDateTime;
import java.time.ZoneId;
import java.time.format.DateTimeFormatter;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.Random;

@Slf4j
@Component
@RequiredArgsConstructor
public class SsafyApiClient {

    private final SsafyApiProperties ssafyApiProperties;
    private final RestClient restClient;

    // 공통 헤더 생성 (userKey 포함)
    public Map<String, Object> createHeader(String apiName, String userKey) {
        LocalDateTime now = LocalDateTime.now(ZoneId.of("Asia/Seoul"));
        String date = now.format(DateTimeFormatter.ofPattern("yyyyMMdd"));
        String time = now.format(DateTimeFormatter.ofPattern("HHmmss"));
        String uniqueNo = generateUniqueNo(date, time);

        Map<String, Object> header = new HashMap<>();
        header.put("apiName", apiName);
        header.put("transmissionDate", date);
        header.put("transmissionTime", time);
        header.put("institutionCode", ssafyApiProperties.getInstitutionCode());
        header.put("fintechAppNo", ssafyApiProperties.getFintechAppNo());
        header.put("apiServiceCode", apiName);
        header.put("institutionTransactionUniqueNo", uniqueNo);
        header.put("apiKey", ssafyApiProperties.getApiKey());
        if (userKey != null) {
            header.put("userKey", userKey);
        }
        return header;
    }

    // 공통 헤더 생성 (userKey 제외)
    public Map<String, Object> createHeader(String apiName) {
        return createHeader(apiName, null);
    }

    // API 호출 공통 메서드
    public Map<String, Object> post(String url, Map<String, Object> body) {
        return restClient.post()
                .uri(ssafyApiProperties.getBaseUrl() + url)
                .body(body)
                .retrieve()
                .body(Map.class);
    }

    // 기관거래고유번호 생성
    // YYYYMMDDHHmmss + 6자리 난수
    private String generateUniqueNo(String date, String time) {
        int randomNum = new Random().nextInt(900000) + 100000;
        return date + time + randomNum;
    }

    // 1원 인증 요청
    public void sendOneWonAuth(String accountNo, String userKey) {
        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader("openAccountAuth", userKey));
        body.put("accountNo", accountNo);
        body.put("authText", ssafyApiProperties.getAuthText());

        post("/edu/accountAuth/openAccountAuth", body);
    }

    // 1원 인증 확인
    public boolean checkAuthCode(String accountNo,
            String userKey,
            String authCode) {

        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader("checkAuthCode", userKey));
        body.put("accountNo", accountNo);
        body.put("authText", ssafyApiProperties.getAuthText());
        body.put("authCode", authCode);

        Map<String, Object> response = post(
                "/edu/accountAuth/checkAuthCode", body);

        Map<String, Object> rec = (Map<String, Object>) response.get("REC");
        return "SUCCESS".equals(rec.get("status"));
    }

    // 계좌 이체 (환전 시 플랫폼 > 소비자)
    public void transfer(String depositAccountNo, Long amount) {
        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader(
                "updateDemandDepositAccountTransfer",
                ssafyApiProperties.getPlatformUserKey()));
        body.put("depositAccountNo", depositAccountNo);
        body.put("transactionBalance", amount);
        body.put("withdrawalAccountNo",
                ssafyApiProperties.getPlatformAccountNo());
        body.put("depositTransactionSummary", "DDABONG 환전");
        body.put("withdrawalTransactionSummary", "DDABONG 환전");

        post("/edu/demandDeposit/updateDemandDepositAccountTransfer", body);
    }

    // 거래내역에서 인증코드 조회 (시연용)
    public String getAuthCodeFromHistory(String accountNo, String userKey) {
        LocalDateTime now = LocalDateTime.now(ZoneId.of("Asia/Seoul"));
        String today = now.format(DateTimeFormatter.ofPattern("yyyyMMdd"));

        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader(
                "inquireTransactionHistoryList", userKey));
        body.put("accountNo", accountNo);
        body.put("startDate", today);
        body.put("endDate", today);
        body.put("transactionType", "A");
        body.put("orderByType", "DESC");

        Map<String, Object> response = post(
                "/edu/demandDeposit/inquireTransactionHistoryList", body);

        Map<String, Object> rec = (Map<String, Object>) response.get("REC");
        List<Map<String, Object>> list = (List<Map<String, Object>>) rec.get("list");

        // 가장 최근 DDABONG 거래에서 인증코드 추출
        for (Map<String, Object> tx : list) {
            String summary = (String) tx.get("transactionSummary");
            if (summary != null && summary.startsWith(
                    ssafyApiProperties.getAuthText())) {
                return summary.replace(
                        ssafyApiProperties.getAuthText() + " ", "").trim();
            }
        }
        return null;
    }

    // 계좌 입금
    public void deposit(String accountNo, Long amount, String summary) {
        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader("updateDemandDepositAccountDeposit", ssafyApiProperties.getPlatformUserKey()));
        body.put("accountNo", accountNo);
        body.put("transactionBalance", amount);
        body.put("transactionSummary", summary);

        post("/edu/demandDeposit/updateDemandDepositAccountDeposit", body);
    }

    // 플랫폼 계좌 거래내역 조회
    public List<Map<String, Object>> getPlatformTransactions(
            String startDate, String endDate) {

        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader(
                "inquireTransactionHistoryList",
                ssafyApiProperties.getPlatformUserKey()));
        body.put("accountNo", ssafyApiProperties.getPlatformAccountNo());
        body.put("startDate", startDate);
        body.put("endDate", endDate);
        body.put("transactionType", "A");
        body.put("orderByType", "DESC");

        Map<String, Object> response = post(
                "/edu/demandDeposit/inquireTransactionHistoryList",
                body);

        Map<String, Object> rec = (Map<String, Object>) response.get("REC");
        return (List<Map<String, Object>>) rec.get("list");
    }

    // 계좌 잔액 조회
    public Long getAccountBalance(String accountNo, String userKey) {
        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader(
                "inquireDemandDepositAccountBalance", userKey));
        body.put("accountNo", accountNo);

        Map<String, Object> response = post(
                "/edu/demandDeposit/inquireDemandDepositAccountBalance",
                body);

        Map<String, Object> rec = (Map<String, Object>) response.get("REC");
        return Long.parseLong((String) rec.get("accountBalance"));
    }

    // 계좌 거래내역 조회
    public Map<String, Object> getAccountTransactions(
            String accountNo, String userKey,
            String startDate, String endDate) {

        Map<String, Object> body = new HashMap<>();
        body.put("Header", createHeader(
                "inquireTransactionHistoryList", userKey));
        body.put("accountNo", accountNo);
        body.put("startDate", startDate);
        body.put("endDate", endDate);
        body.put("transactionType", "A");
        body.put("orderByType", "DESC");

        Map<String, Object> response = post(
                "/edu/demandDeposit/inquireTransactionHistoryList",
                body);

        return (Map<String, Object>) response.get("REC");
    }
}