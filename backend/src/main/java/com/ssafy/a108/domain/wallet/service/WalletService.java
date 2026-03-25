package com.ssafy.a108.domain.wallet.service;

import com.ssafy.a108.domain.wallet.dto.WalletAddressResponse;
import com.ssafy.a108.domain.wallet.dto.WalletBalanceResponse;
import com.ssafy.a108.domain.wallet.dto.WalletOnchainBalanceResponse;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.web3j.crypto.WalletUtils;
import com.ssafy.a108.infra.blockchain.RewardTokenContract;

import java.math.BigDecimal;
import java.math.BigInteger;
import java.math.RoundingMode;

@Service
public class WalletService {

    private final WalletRepository walletRepository;
    private final com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository walletTransactionRepository;
    private final RewardTokenContract rewardTokenContract;

    public WalletService(WalletRepository walletRepository,
                         com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository walletTransactionRepository,
                         RewardTokenContract rewardTokenContract) {
        this.walletRepository = walletRepository;
        this.walletTransactionRepository = walletTransactionRepository;
        this.rewardTokenContract = rewardTokenContract;
    }

    @Transactional(readOnly = true)
    public WalletBalanceResponse getCustomerWalletBalance(Integer userId) {
        Wallet wallet = walletRepository.findByUsers_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));
        return WalletBalanceResponse.builder()
                .walletId(wallet.getWalletId())
                .walletAddress(wallet.getWalletAddress())
                .balance(wallet.getBalance())
                .updatedAt(wallet.getUpdatedAt())
                .build();
    }

    @Transactional(readOnly = true)
    public com.ssafy.a108.domain.wallet.dto.WalletTransactionHistoryResponse getWalletTransactions(
            Integer userId, String txType, String txDirection, int page, int size) {
        Wallet wallet = walletRepository.findByUsers_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

        com.ssafy.a108.domain.wallet.entity.WalletTxType parsedType = parseTxType(txType);
        com.ssafy.a108.domain.wallet.entity.TxDirection parsedDirection = parseTxDirection(txDirection);

        org.springframework.data.domain.PageRequest pageRequest =
                org.springframework.data.domain.PageRequest.of(page, size,
                        org.springframework.data.domain.Sort.by(org.springframework.data.domain.Sort.Direction.DESC, "createdAt"));

        org.springframework.data.domain.Page<com.ssafy.a108.domain.wallet.dto.WalletTransactionResponse> pageResult =
                walletTransactionRepository.findWalletTransactions(wallet.getWalletId(), parsedType, parsedDirection, pageRequest);

        return com.ssafy.a108.domain.wallet.dto.WalletTransactionHistoryResponse.builder()
                .balance(wallet.getBalance())
                .transactions(pageResult.getContent())
                .totalCount(pageResult.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    private com.ssafy.a108.domain.wallet.entity.WalletTxType parseTxType(String txType) {
        if (txType == null || txType.isBlank()) {
            return null;
        }
        try {
            return com.ssafy.a108.domain.wallet.entity.WalletTxType.valueOf(txType.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BusinessException(ErrorCode.INVALID_TX_TYPE);
        }
    }

    private com.ssafy.a108.domain.wallet.entity.TxDirection parseTxDirection(String txDirection) {
        if (txDirection == null || txDirection.isBlank()) {
            return null;
        }
        try {
            return com.ssafy.a108.domain.wallet.entity.TxDirection.valueOf(txDirection.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BusinessException(ErrorCode.INVALID_TX_DIRECTION);
        }
    }

    @Transactional
    public WalletAddressResponse updateWalletAddress(Integer userId, String walletAddress) {
        if (walletAddress == null || walletAddress.isBlank() || !WalletUtils.isValidAddress(walletAddress)) {
            throw new BusinessException(ErrorCode.INVALID_WALLET_ADDRESS);
        }
        Wallet wallet = walletRepository.findByUsers_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));
        wallet.updateAddress(walletAddress);
        return WalletAddressResponse.builder()
                .walletId(wallet.getWalletId())
                .walletAddress(wallet.getWalletAddress())
                .updatedAt(wallet.getUpdatedAt())
                .build();
    }

    @Transactional(readOnly = true)
    public WalletOnchainBalanceResponse getOnchainBalance(Integer userId) {
        Wallet wallet = walletRepository.findByUsers_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));
        String walletAddress = wallet.getWalletAddress();
        if (walletAddress == null || walletAddress.isBlank() || !WalletUtils.isValidAddress(walletAddress)) {
            throw new BusinessException(ErrorCode.INVALID_WALLET_ADDRESS);
        }

        int decimals = rewardTokenContract.getTokenDecimals();
        BigInteger rawBalance = rewardTokenContract.balanceOf(walletAddress);
        BigDecimal humanBalance = new BigDecimal(rawBalance)
                .movePointLeft(decimals)
                .setScale(decimals, RoundingMode.DOWN);

        return WalletOnchainBalanceResponse.builder()
                .walletAddress(walletAddress)
                .tokenAddress(rewardTokenContract.getTokenAddress())
                .decimals(decimals)
                .rawBalance(rawBalance.toString())
                .balance(humanBalance.toPlainString())
                .build();
    }
}
