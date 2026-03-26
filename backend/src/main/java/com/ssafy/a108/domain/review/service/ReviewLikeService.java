package com.ssafy.a108.domain.review.service;

import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyKey;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyRequestType;
import com.ssafy.a108.domain.blockchain.repository.BlockchainTransactionRepository;
import com.ssafy.a108.domain.blockchain.repository.IdempotencyKeyRepository;
import com.ssafy.a108.domain.blockchain.service.BlockchainService;
import com.ssafy.a108.domain.blockchain.service.IdempotencyService;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.reward.entity.RewardTransaction;
import com.ssafy.a108.domain.reward.entity.RewardType;
import com.ssafy.a108.domain.reward.repository.RewardTransactionRepository;
import com.ssafy.a108.domain.review.dto.ReviewLikeResponse;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.review.entity.ReviewLike;
import com.ssafy.a108.domain.review.entity.ReviewStatus;
import com.ssafy.a108.domain.review.repository.ReviewLikeRepository;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletTransaction;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisService;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.UUID;

@Service
public class ReviewLikeService {

        private static final Duration LOCK_TTL = Duration.ofSeconds(10);
        private static final String LOCK_PREFIX = "lock:review-like:";

        private final ReviewRepository reviewRepository;
        private final ReviewLikeRepository reviewLikeRepository;
        private final OrderRepository orderRepository;
        private final RewardTransactionRepository rewardTransactionRepository;
        private final WalletRepository walletRepository;
        private final WalletTransactionRepository walletTransactionRepository;
        private final BlockchainTransactionRepository blockchainTransactionRepository;
        private final IdempotencyKeyRepository idempotencyKeyRepository;
        private final IdempotencyService idempotencyService;
        private final BlockchainService blockchainService;
        private final RedisService redisService;

        public ReviewLikeService(ReviewRepository reviewRepository,
                        ReviewLikeRepository reviewLikeRepository,
                        OrderRepository orderRepository,
                        RewardTransactionRepository rewardTransactionRepository,
                        WalletRepository walletRepository,
                        WalletTransactionRepository walletTransactionRepository,
                        BlockchainTransactionRepository blockchainTransactionRepository,
                        IdempotencyKeyRepository idempotencyKeyRepository,
                        IdempotencyService idempotencyService,
                        BlockchainService blockchainService,
                        RedisService redisService) {
                this.reviewRepository = reviewRepository;
                this.reviewLikeRepository = reviewLikeRepository;
                this.orderRepository = orderRepository;
                this.rewardTransactionRepository = rewardTransactionRepository;
                this.walletRepository = walletRepository;
                this.walletTransactionRepository = walletTransactionRepository;
                this.blockchainTransactionRepository = blockchainTransactionRepository;
                this.idempotencyKeyRepository = idempotencyKeyRepository;
                this.idempotencyService = idempotencyService;
                this.blockchainService = blockchainService;
                this.redisService = redisService;
        }

        @Transactional
        public ReviewLikeResponse createReviewLike(Integer customerId, Integer reviewId,
                        Integer orderId, String idempotencyKey) {
                idempotencyService.validateAndReserve(idempotencyKey, IdempotencyRequestType.REWARD_PAY);
                String lockKey = LOCK_PREFIX + orderId;
                String lockValue = UUID.randomUUID().toString();
                if (!redisService.acquireLock(lockKey, lockValue, LOCK_TTL)) {
                        idempotencyService.releaseReservation(idempotencyKey, IdempotencyRequestType.REWARD_PAY);
                        throw new BusinessException(ErrorCode.DUPLICATE_REQUEST);
                }
                try {
                        Review review = reviewRepository.findDetailByReviewId(reviewId)
                                        .orElseThrow(() -> new BusinessException(ErrorCode.REVIEW_NOT_FOUND));
                        if (review.getReviewStatus() != ReviewStatus.ACTIVE) {
                                throw new BusinessException(ErrorCode.REVIEW_NOT_FOUND);
                        }

                        Order reviewOrder = review.getOrder();
                        Integer reviewerId = reviewOrder.getCustomer().getCustomerId();
                        if (reviewerId.equals(customerId)) {
                                throw new BusinessException(ErrorCode.SELF_LIKE_NOT_ALLOWED);
                        }

                        Order order = orderRepository.findByOrderIdAndCustomer_CustomerId(orderId, customerId)
                                        .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                        Store reviewStore = reviewOrder.getStore();
                        if (!order.getStore().getStoreId().equals(reviewStore.getStoreId())) {
                                throw new BusinessException(ErrorCode.DIFFERENT_STORE);
                        }

                        LocalDateTime deliveredAt = order.getDeliveredAt();
                        if (deliveredAt == null || deliveredAt.isBefore(LocalDateTime.now().minusDays(3))) {
                                throw new BusinessException(ErrorCode.LIKE_PERIOD_EXPIRED);
                        }

                        long usedLikeCount = reviewLikeRepository.countByOrder_OrderId(orderId);
                        if (usedLikeCount >= order.getLikeQuota()) {
                                throw new BusinessException(ErrorCode.LIKE_QUOTA_EXCEEDED);
                        }

                        if (reviewLikeRepository.existsByReview_ReviewIdAndCustomer_CustomerId(reviewId, customerId)) {
                                throw new BusinessException(ErrorCode.DUPLICATE_LIKE);
                        }

                        Customer liker = order.getCustomer();
                        ReviewLike reviewLike = reviewLikeRepository.save(
                                        ReviewLike.builder()
                                                        .review(review)
                                                        .customer(liker)
                                                        .order(order)
                                                        .build());

                        int totalReward = reviewStore.getStoreRewardAmount();
                        int reviewerReward = totalReward * 80 / 100;
                        int likerReward = totalReward - reviewerReward;

                        RewardTransaction reviewerTx = rewardTransactionRepository.save(
                                        RewardTransaction.builder()
                                                        .reviewLike(reviewLike)
                                                        .customer(reviewOrder.getCustomer())
                                                        .review(review)
                                                        .rewardType(RewardType.REVIEWER)
                                                        .rewardAmount(reviewerReward)
                                                        .build());
                        RewardTransaction likerTx = rewardTransactionRepository.save(
                                        RewardTransaction.builder()
                                                        .reviewLike(reviewLike)
                                                        .customer(liker)
                                                        .review(review)
                                                        .rewardType(RewardType.LIKER)
                                                        .rewardAmount(likerReward)
                                                        .build());

                        Wallet reviewerWallet = walletRepository.findByUser_UserId(reviewerId)
                                        .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));
                        Wallet likerWallet = walletRepository.findByUser_UserId(customerId)
                                        .orElseThrow(() -> new BusinessException(ErrorCode.WALLET_NOT_FOUND));

                        reviewerWallet.increaseBalance(reviewerReward);
                        likerWallet.increaseBalance(likerReward);

                        walletTransactionRepository.save(
                                        WalletTransaction.builder()
                                                        .walletTxType(WalletTxType.REWARD)
                                                        .txDirection(TxDirection.IN)
                                                        .txAmount(reviewerReward)
                                                        .referenceId(reviewerTx.getRewardTransactionId())
                                                        .wallet(reviewerWallet)
                                                        .build());
                        walletTransactionRepository.save(
                                        WalletTransaction.builder()
                                                        .walletTxType(WalletTxType.REWARD)
                                                        .txDirection(TxDirection.IN)
                                                        .txAmount(likerReward)
                                                        .referenceId(likerTx.getRewardTransactionId())
                                                        .wallet(likerWallet)
                                                        .build());

                        String reviewerTxHash = blockchainService.transferRewardToken(
                                        reviewerWallet.getWalletAddress(), reviewerReward);
                        String likerTxHash = blockchainService.transferRewardToken(
                                        likerWallet.getWalletAddress(), likerReward);

                        blockchainTransactionRepository.save(
                                        BlockchainTransaction.builder()
                                                        .txHash(reviewerTxHash)
                                                        .contractAddress(blockchainService.getRewardTokenAddress())
                                                        .txType(BlockchainTxType.REWARD_TRANSFER)
                                                        .referenceId(reviewerTx.getRewardTransactionId())
                                                        .build());
                        blockchainTransactionRepository.save(
                                        BlockchainTransaction.builder()
                                                        .txHash(likerTxHash)
                                                        .contractAddress(blockchainService.getRewardTokenAddress())
                                                        .txType(BlockchainTxType.REWARD_TRANSFER)
                                                        .referenceId(likerTx.getRewardTransactionId())
                                                        .build());

                        idempotencyKeyRepository.save(
                                        IdempotencyKey.builder()
                                                        .idempotencyKey(idempotencyKey)
                                                        .requestType(IdempotencyRequestType.REWARD_PAY)
                                                        .referenceId(reviewLike.getReviewLikeId())
                                                        .build());

                        int remainLikeQuota = (int) (order.getLikeQuota() - (usedLikeCount + 1));

                        return ReviewLikeResponse.builder()
                                        .reviewLikeId(reviewLike.getReviewLikeId())
                                        .reviewId(review.getReviewId())
                                        .orderId(order.getOrderId())
                                        .reviewerReward(reviewerReward)
                                        .likerReward(likerReward)
                                        .remainLikeQuota(remainLikeQuota)
                                        .createdAt(reviewLike.getCreatedAt())
                                        .build();
                } catch (RuntimeException e) {
                        idempotencyService.releaseReservation(idempotencyKey, IdempotencyRequestType.REWARD_PAY);
                        throw e;
                } finally {
                        redisService.releaseLock(lockKey, lockValue);
                }
        }
}
