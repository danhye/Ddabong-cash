package com.ssafy.a108.domain.account.dto.response;

import com.ssafy.a108.domain.account.entity.Account;
import lombok.Getter;

import java.time.LocalDateTime;

@Getter
public class AccountResponse {

    private final Integer accountId;
    private final String bankCode;
    private final String bankName;
    private final String accountNo;
    private final LocalDateTime createdAt;

    public AccountResponse(Account account, String maskedAccountNo) {
        this.accountId = account.getAccountId();
        this.bankCode = account.getBankCode();
        this.bankName = getBankName(account.getBankCode());
        this.accountNo = maskedAccountNo;
        this.createdAt = account.getCreatedAt();
    }

    // 은행코드 → 은행명 변환
    public static String getBankName(String bankCode) {
        return switch (bankCode) {
            case "001" -> "한국은행";
            case "002" -> "산업은행";
            case "003" -> "기업은행";
            case "004" -> "국민은행";
            case "011" -> "농협은행";
            case "020" -> "우리은행";
            case "023" -> "SC제일은행";
            case "027" -> "시티은행";
            case "032" -> "대구은행";
            case "034" -> "광주은행";
            case "035" -> "제주은행";
            case "037" -> "전북은행";
            case "039" -> "경남은행";
            case "045" -> "새마을금고";
            case "081" -> "KEB하나은행";
            case "088" -> "신한은행";
            case "090" -> "카카오뱅크";
            case "999" -> "싸피은행";
            default -> "알 수 없는 은행";
        };
    }
}