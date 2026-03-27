package com.ssafy.a108.domain.account.service;

import com.ssafy.a108.domain.account.dto.request.AccountAuthConfirmRequest;
import com.ssafy.a108.domain.account.dto.request.AccountAuthRequest;
import com.ssafy.a108.domain.account.dto.response.AccountAuthResponse;
import com.ssafy.a108.domain.account.dto.response.AccountBalanceResponse;
import com.ssafy.a108.domain.account.dto.response.AccountResponse;
import com.ssafy.a108.domain.account.dto.response.AccountTransactionResponse;

public interface AccountService {

    // 1원 인증 요청
    AccountAuthResponse requestAuth(Integer userId, AccountAuthRequest request);

    // 1원 인증 확인 + 계좌 등록
    AccountResponse confirmAuth(Integer userId, AccountAuthConfirmRequest request);

    // 계좌 조회
    AccountResponse getAccount(Integer userId);

    // 소비자 계좌 잔액 조회
    AccountBalanceResponse getAccountBalance(Integer userId);

    // 소비자 계좌 내역 조회
    AccountTransactionResponse getAccountTransactions(
            Integer userId, String startDate, String endDate);
}