package com.ssafy.a108.domain.exchange.service;

import com.ssafy.a108.domain.account.entity.Account;
import com.ssafy.a108.domain.account.repository.AccountRepository;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyKey;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyRequestType;
import com.ssafy.a108.domain.blockchain.repository.BlockchainTransactionRepository;
import com.ssafy.a108.domain.blockchain.repository.IdempotencyKeyRepository;
import com.ssafy.a108.domain.blockchain.service.IdempotencyService;
import com.ssafy.a108.domain.exchange.dto.CreateExchangeRequest;
import com.ssafy.a108.domain.exchange.dto.ExchangeHistoryResponse;
import com.ssafy.a108.domain.exchange.dto.ExchangeResponse;
import com.ssafy.a108.domain.exchange.entity.Exchange;
import com.ssafy.a108.domain.exchange.entity.ExchangeLog;
import com.ssafy.a108.domain.exchange.entity.ExchangeLogType;
import com.ssafy.a108.domain.exchange.entity.ExchangeStatus;
import com.ssafy.a108.domain.exchange.repository.ExchangeLogRepository;
import com.ssafy.a108.domain.exchange.repository.ExchangeRepository;
import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletTransaction;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.common.util.AesEncryptor;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.blockchain.RewardTokenContract;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
public class ExchangeService {

    private static final String DEAD_ADDRESS = "0x000000000000000000000000000000000000dEaD";

    private final ExchangeRepository exchangeRepository;
    private final ExchangeLogRepository exchangeLogRepository;
    private final WalletRepository walletRepository;
    private final WalletTransactionRepository walletTransactionRepository;
    private final AccountRepository accountRepository;
    private final SsafyApiClient ssafyApiClient;
    private final RewardTokenContract rewardTokenContract;
    private final BlockchainTransactionRepository blockchainTransactionRepository;
    private final IdempotencyKeyRepository idempotencyKeyRepository;
    private final IdempotencyService idempotencyService;
    private final AesEncryptor aesEncryptor;

    public ExchangeService(ExchangeRepository exchangeRepository,
                           ExchangeLogRepository exchangeLogRepository,
                           WalletRepository walletRepository,
                           WalletTransactionRepository walletTransactionRepository,
                           AccountRepository accountRepository,
                           SsafyApiClient ssafyApiClient,
                           RewardTokenContract rewardTokenContract,
                           BlockchainTransactionRepository blockchainTransactionRepository,
                           IdempotencyKeyRepository idempotencyKeyRepository,
                           IdempotencyService idempotencyService,
                           AesEncryptor aesEncryptor) {
        this.exchangeRepository = exchangeRepository;
        this.exchangeLogRepository = exchangeLogRepository;
        this.walletRepository = walletRepository;
        this.walletTransactionRepository = walletTransactionRepository;
        this.accountRepository = accountRepository;
        this.ssafyApiClient = ssafyApiClient;
        this.rewardTokenContract = rewardTokenContract;
        this.blockchainTransactionRepository = blockchainTransactionRepository;
        this.idempotencyKeyRepository = idempotencyKeyRepository;
        this.idempotencyService = idempotencyService;
        this.aesEncryptor = aesEncryptor;
    }

    @Transactional
    public ExchangeResponse requestExchange(Integer userId, CreateExchangeRequest request, String idempotencyKey) {
        idempotencyService.validateAndReserve(idempotencyKey, IdempotencyRequestType.EXCHANGE_REQUEST);

        Exchange exchange = null;
        Wallet wallet = null;
        boolean balanceDeducted = false;
        Integer amount = request.getExchangeAmount();

        try {
            if (amount == null || amount < 1) {
                throw new BusinessException(ErrorCode.INVALID_AMOUNT);
            }

            Account account = accountRepository.findById(request.getAccountId())
                    .orElseThrow(() -> new BusinessException(ErrorCode.ACCOUNT_NOT_FOUND));
            if (account.getUser() == null || !account.getUser().getUserId().equals(userId)) {
                throw new BusinessException(ErrorCode.ACCOUNT_NOT_FOUND);
            }

            wallet = walletRepository.findByUser_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                    .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

            if (wallet.getBalance() < amount) {
                throw new BusinessException(ErrorCode.INSUFFICIENT_BALANCE);
            }

            exchange = exchangeRepository.save(Exchange.builder()
                    .wallet(wallet)
                    .account(account)
                    .exchangeAmount(amount)
                    .build());

            saveLog(exchange, ExchangeLogType.REQUESTED, "Exchange requested.");
            saveLog(exchange, ExchangeLogType.CHECK, "Account and balance verified.");

            wallet.decreaseBalance(amount);
            balanceDeducted = true;

            walletTransactionRepository.save(WalletTransaction.builder()
                    .walletTxType(WalletTxType.EXCHANGE)
                    .txDirection(TxDirection.OUT)
                    .txAmount(amount)
                    .referenceId(exchange.getExchangeId())
                    .wallet(wallet)
                    .build());

            saveLog(exchange, ExchangeLogType.DEDUCT, "Wallet balance deducted.");

            try {
                String decrpytedAccountNo = aesEncryptor.decrypt(account.getAccountNumber());
                ssafyApiClient.transfer(decrpytedAccountNo, amount.longValue());
            } catch (RuntimeException e) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, "SSAFY transfer failed.");
            }

            saveLog(exchange, ExchangeLogType.TRANSFER, "SSAFY transfer completed.");

            // 서버 개인키로 소각
//            String burnTxHash = rewardTokenContract.transfer(DEAD_ADDRESS, amount);

            // 소비자 개인키로 소각 (변경)
            Wallet userWallet = walletRepository
                    .findByUser_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                    .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

            String decryptedPrivateKey = aesEncryptor.decrypt(
                    userWallet.getEncryptedPrivateKey());

            String burnTxHash = rewardTokenContract.transferWithPrivateKey(
                    DEAD_ADDRESS, amount, decryptedPrivateKey);

            blockchainTransactionRepository.save(BlockchainTransaction.builder()
                    .txHash(burnTxHash)
                    .contractAddress(rewardTokenContract.getTokenAddress())
                    .txType(BlockchainTxType.TOKEN_BURN)
                    .referenceId(exchange.getExchangeId())
                    .build());

            exchange.complete();
            saveLog(exchange, ExchangeLogType.COMPLETED, "Exchange completed.");

            idempotencyKeyRepository.save(IdempotencyKey.builder()
                    .idempotencyKey(idempotencyKey)
                    .requestType(IdempotencyRequestType.EXCHANGE_REQUEST)
                    .referenceId(exchange.getExchangeId())
                    .build());

            return ExchangeResponse.builder()
                    .exchangeId(exchange.getExchangeId())
                    .exchangeAmount(exchange.getExchangeAmount())
                    .exchangeStatus(exchange.getExchangeStatus().name())
                    .remainBalance(wallet.getBalance())
                    .blockchainTxHash(burnTxHash)
                    .requestedAt(exchange.getRequestedAt())
                    .processedAt(exchange.getProcessedAt())
                    .build();
        } catch (RuntimeException e) {
            if (exchange != null) {
                exchange.fail("Exchange failed.");
                saveLog(exchange, ExchangeLogType.FAILED, "Exchange failed.");
            }
            if (balanceDeducted && wallet != null) {
                wallet.increaseBalance(amount);
            }
            idempotencyService.releaseReservation(idempotencyKey, IdempotencyRequestType.EXCHANGE_REQUEST);
            throw e;
        }
    }

    private void saveLog(Exchange exchange, ExchangeLogType logType, String message) {
        exchangeLogRepository.save(ExchangeLog.builder()
                .exchange(exchange)
                .logType(logType)
                .logMessage(message)
                .build());
    }

    @Transactional(readOnly = true)
    public ExchangeHistoryResponse getMyExchanges(Integer userId, String status, int page, int size) {
        Wallet wallet = walletRepository.findByUser_UserIdAndWalletType(userId, WalletType.CUSTOMER)
                .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

        ExchangeStatus parsedStatus = parseStatus(status);
        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "requestedAt"));
        Page<Exchange> exchangePage;
        if (parsedStatus == null) {
            exchangePage = exchangeRepository.findByWallet_WalletId(wallet.getWalletId(), pageRequest);
        } else {
            exchangePage = exchangeRepository.findByWallet_WalletIdAndExchangeStatus(
                    wallet.getWalletId(), parsedStatus, pageRequest);
        }

        List<ExchangeHistoryResponse.ExchangeHistoryItem> items = exchangePage.getContent().stream()
                .map(exchange -> {
                    Account account = exchange.getAccount();
                    String decryptedAccount = aesEncryptor.decrypt(account.getAccountNumber());
                    String maskedAccount = aesEncryptor.maskAccountNumber(decryptedAccount);
                    return ExchangeHistoryResponse.ExchangeHistoryItem.builder()
                            .exchangeId(exchange.getExchangeId())
                            .exchangeAmount(exchange.getExchangeAmount())
                            .exchangeStatus(exchange.getExchangeStatus().name())
                            .bankCode(account.getBankCode())
                            .accountNumber(maskedAccount)
                            .failReason(exchange.getFailReason())
                            .requestedAt(exchange.getRequestedAt())
                            .processedAt(exchange.getProcessedAt())
                            .build();
                })
                .toList();

        return ExchangeHistoryResponse.builder()
                .exchanges(items)
                .totalCount(exchangePage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    private ExchangeStatus parseStatus(String status) {
        if (status == null || status.isBlank()) {
            return null;
        }
        try {
            return ExchangeStatus.valueOf(status.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }
    }
}
