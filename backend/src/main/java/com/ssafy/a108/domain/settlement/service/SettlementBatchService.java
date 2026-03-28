package com.ssafy.a108.domain.settlement.service;

import com.ssafy.a108.domain.account.entity.Account;
import com.ssafy.a108.domain.account.repository.AccountRepository;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.repository.BlockchainTransactionRepository;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.repository.ReviewLikeRepository;
import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletTransaction;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.common.util.AesEncryptor;
import com.ssafy.a108.global.config.SsafyApiProperties;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.blockchain.RewardTokenContract;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.LocalDateTime;
import java.util.List;

@Slf4j
@Service
@RequiredArgsConstructor
public class SettlementBatchService {

    private final OrderRepository orderRepository;
    private final SettlementRepository settlementRepository;
    private final ReviewLikeRepository reviewLikeRepository;
    private final AccountRepository accountRepository;
    private final WalletRepository walletRepository;
    private final WalletTransactionRepository walletTransactionRepository;
    private final SsafyApiClient ssafyApiClient;
    private final SsafyApiProperties ssafyApiProperties;
    private final AesEncryptor aesEncryptor;
    private final RewardTokenContract rewardTokenContract;
    private final BlockchainTransactionRepository blockchainTransactionRepository;

    private static final String DEAD_ADDRESS =
            "0x000000000000000000000000000000000000dEaD";

    // 매일 자정 실행
    @Scheduled(cron = "0 0 0 * * *", zone = "Asia/Seoul")
//    @Scheduled(cron = "0 * * * * *" , zone = "Asia/Seoul")  // 매 분 0초마다 (테스트용)
    public void processSettlements() {
        log.info("=== 정산 배치 시작 ===");

        LocalDateTime cutoff = LocalDateTime.now().minusDays(3);
        List<Order> orders = orderRepository.findSettlementTargets(cutoff);

        log.info("정산 대상 주문 수: {}", orders.size());

        for (Order order : orders) {
            try {
                processSettlement(order);
            } catch (Exception e) {
                log.error("주문 {} 정산 실패: {}",
                        order.getOrderId(), e.getMessage());
            }
        }

        log.info("=== 정산 배치 종료 ===");
    }

    @Transactional
    public void processSettlement(Order order) {

        // 1. 사용된 좋아요 수 조회
        long usedLikeCount = reviewLikeRepository
                .countByOrder_OrderId(order.getOrderId());

        // 2. 보상 계산
        int rewardPool = order.getRewardPool();
        int likeQuota = order.getLikeQuota();
        int rewardPerLike = likeQuota > 0
                ? rewardPool / likeQuota : 0;
        int rewardPaid = (int) (rewardPerLike * usedLikeCount);
        int rewardRefunded = rewardPool - rewardPaid;

        log.info("주문 {} 정산 계산 - rewardPool: {}, rewardPaid: {}, rewardRefunded: {}",
                order.getOrderId(), rewardPool, rewardPaid, rewardRefunded);

        // 3. settlements 생성
        com.ssafy.a108.domain.business.entity.Business business = order.getStore().getBusiness();
        Settlement settlement = Settlement.builder()
                .order(order)
                .totalRewardPool(rewardPool)
                .rewardPaid(rewardPaid)
                .rewardRefunded(rewardRefunded)
                .bankCode(business.getBankCode())
                .accountNo(business.getAccountNo())
                .status("COMPLETED")
                .settledAt(LocalDateTime.now())
                .build();
        settlementRepository.save(settlement);

        // 4. 사업자 계좌 조회
        Integer businessId = order.getStore().getBusiness().getBusinessId();
        Account businessAccount = accountRepository
                .findByUser_UserId(businessId)
                .orElse(null);

        if (businessAccount == null) {
            log.warn("주문 {} 사업자 계좌 없음 - 정산 보류",
                    order.getOrderId());
            return;
        }

        // 5. 플랫폼 계좌 → 사업자 계좌 이체
        // 이체 금액 = 주문금액(입금된것) + 남은 보상금
        // 플랫폼에 입금된 금액: order_amount - reward_pool
        // 사업자에게 줄 금액: (order_amount - reward_pool) + rewardRefunded
        //                   = order_amount - rewardPaid
        int transferAmount = order.getOrderAmount() - rewardPaid;

        if (transferAmount > 0) {
            String decryptedAccountNo = aesEncryptor.decrypt(
                    businessAccount.getAccountNumber());

            ssafyApiClient.transfer(
                    decryptedAccountNo,
                    (long) transferAmount
            );

            log.info("주문 {} 사업자 계좌 이체 완료 - 금액: {}",
                    order.getOrderId(), transferAmount);
        }

        // 6. 플랫폼 지갑 balance 차감 + 토큰 소각
        if (rewardRefunded > 0) {
            Wallet platformWallet = walletRepository
                    .findById(ssafyApiProperties.getPlatformWalletId())
                    .orElseThrow(() -> new BusinessException(
                            ErrorCode.WALLET_NOT_FOUND));
            platformWallet.decreaseBalance(rewardRefunded);

            walletTransactionRepository.save(
                    WalletTransaction.builder()
                            .walletTxType(WalletTxType.REFUND)
                            .txDirection(TxDirection.OUT)
                            .txAmount(rewardRefunded)
                            .referenceId(settlement.getSettlementsId())
                            .wallet(platformWallet)
                            .build()
            );

            // 플랫폼 지갑 개인키로 블록체인 토큰 소각
            String burnTxHash = rewardTokenContract.transferWithPrivateKey(
                    DEAD_ADDRESS,
                    rewardRefunded,
                    ssafyApiProperties.getPlatformWalletPrivateKey()
            );

            blockchainTransactionRepository.save(
                    BlockchainTransaction.builder()
                            .txHash(burnTxHash)
                            .contractAddress(
                                    rewardTokenContract.getTokenAddress())
                            .txType(BlockchainTxType.TOKEN_BURN)
                            .referenceId(settlement.getSettlementsId())
                            .build()
            );

            log.info("주문 {} 남은 토큰 소각 완료 - amount: {}",
                    order.getOrderId(), rewardRefunded);
        }
    }
}