package com.ssafy.a108.domain.account.dto.response;

import lombok.Builder;
import lombok.Getter;

import java.util.List;

@Getter
@Builder
public class AccountTransactionResponse {

    private String bankName;
    private String accountNo;
    private Long balance;
    private List<TransactionInfo> transactions;

    @Getter
    @Builder
    public static class TransactionInfo {
        private String transactionDate;
        private String transactionTime;
        private String transactionTypeName;
        private Long transactionBalance;
        private Long transactionAfterBalance;
        private String transactionSummary;
    }
}