package com.ssafy.a108.domain.blockchain.service;

import com.ssafy.a108.domain.blockchain.dto.ReviewContractDetailResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractListItem;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractListResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractOnchainResponse;
import com.ssafy.a108.domain.blockchain.dto.ReviewContractResponse;
import com.ssafy.a108.domain.blockchain.dto.StoreReviewContractListItem;
import com.ssafy.a108.domain.blockchain.dto.StoreReviewContractListResponse;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyKey;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyRequestType;
import com.ssafy.a108.domain.blockchain.repository.BlockchainTransactionRepository;
import com.ssafy.a108.domain.blockchain.repository.IdempotencyKeyRepository;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisService;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;
import java.util.UUID;

@Service
public class ContractService {

    private static final Duration LOCK_TTL = Duration.ofSeconds(10);
    private static final String LOCK_PREFIX = "lock:review-contract:";

    private final OrderRepository orderRepository;
    private final ReviewRepository reviewRepository;
    private final StoreRepository storeRepository;
    private final BlockchainTransactionRepository blockchainTransactionRepository;
    private final IdempotencyKeyRepository idempotencyKeyRepository;
    private final IdempotencyService idempotencyService;
    private final BlockchainService blockchainService;
    private final RedisService redisService;

    public ContractService(OrderRepository orderRepository,
                           ReviewRepository reviewRepository,
                           StoreRepository storeRepository,
                           BlockchainTransactionRepository blockchainTransactionRepository,
                           IdempotencyKeyRepository idempotencyKeyRepository,
                           IdempotencyService idempotencyService,
                           BlockchainService blockchainService,
                           RedisService redisService) {
        this.orderRepository = orderRepository;
        this.reviewRepository = reviewRepository;
        this.storeRepository = storeRepository;
        this.blockchainTransactionRepository = blockchainTransactionRepository;
        this.idempotencyKeyRepository = idempotencyKeyRepository;
        this.idempotencyService = idempotencyService;
        this.blockchainService = blockchainService;
        this.redisService = redisService;
    }

    @Transactional
    public ReviewContractResponse submitReviewContract(Integer customerId, Integer orderId,
                                                       String idempotencyKey) {
        idempotencyService.validateAndReserve(idempotencyKey, IdempotencyRequestType.REVIEW_CONTRACT_SUBMIT);
        String lockKey = LOCK_PREFIX + orderId;
        String lockValue = UUID.randomUUID().toString();
        if (!redisService.acquireLock(lockKey, lockValue, LOCK_TTL)) {
            idempotencyService.releaseReservation(idempotencyKey, IdempotencyRequestType.REVIEW_CONTRACT_SUBMIT);
            throw new BusinessException(ErrorCode.DUPLICATE_REQUEST);
        }
        try {
            Order order = orderRepository.findByOrderId(orderId)
                    .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));
            if (!order.getCustomer().getCustomerId().equals(customerId)) {
                throw new BusinessException(ErrorCode.FORBIDDEN);
            }
            validateOrder(order);

            if (reviewRepository.existsByOrder_OrderId(orderId)) {
                throw new BusinessException(ErrorCode.CONTRACT_ALREADY_EXISTS);
            }

            // 블록체인 계약 기록 (Review 엔티티 없이 Order 정보로만 기록)
            LocalDateTime expiredAt = order.getDeliveredAt().plusDays(3);
            String txHash = blockchainService.recordReviewContract(order, expiredAt);

            blockchainTransactionRepository.save(
                    BlockchainTransaction.builder()
                            .txHash(txHash)
                            .contractAddress(blockchainService.getContractAddress())
                            .txType(BlockchainTxType.REVIEW_CONTRACT)
                            .referenceId(order.getOrderId())
                            .build()
            );

            idempotencyKeyRepository.save(
                    IdempotencyKey.builder()
                            .idempotencyKey(idempotencyKey)
                            .requestType(IdempotencyRequestType.REVIEW_CONTRACT_SUBMIT)
                            .referenceId(order.getOrderId()) // Reference current orderId
                            .build()
            );

            return ReviewContractResponse.builder()
                    .contractId(order.getOrderId()) // Using orderId as contract identifier for now
                    .orderId(order.getOrderId())
                    .customerId(order.getCustomer().getCustomerId())
                    .storeId(order.getStore().getStoreId())
                    .rewardPool(order.getRewardPool())
                    .likeQuota(order.getLikeQuota())
                    .expiredAt(expiredAt)
                    .blockchainTxHash(txHash)
                    .createdAt(LocalDateTime.now()) // Placeholder for contract creation time
                    .build();
        } catch (RuntimeException e) {
            idempotencyService.releaseReservation(idempotencyKey, IdempotencyRequestType.REVIEW_CONTRACT_SUBMIT);
            throw e;
        } finally {
            redisService.releaseLock(lockKey, lockValue);
        }
    }

    private void validateOrder(Order order) {
        if (!Boolean.TRUE.equals(order.getReviewContractAgreed())) {
            throw new BusinessException(ErrorCode.NOT_AGREED);
        }
        if (order.getOrderStatus() != OrderStatus.DELIVERED) {
            throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
        }
        if (order.getDeliveredAt() == null) {
            throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
        }
        if (order.getDeliveredAt().isBefore(LocalDateTime.now().minusDays(3))) {
            throw new BusinessException(ErrorCode.REVIEW_PERIOD_EXPIRED);
        }
    }

    @Transactional(readOnly = true)
    public ReviewContractDetailResponse getReviewContractDetail(Integer userId, Integer contractId) {
        Order order = orderRepository.findByOrderIdWithDetails(contractId)
                .orElseThrow(() -> new BusinessException(ErrorCode.CONTRACT_NOT_FOUND));

        if (!Boolean.TRUE.equals(order.getReviewContractAgreed())) {
            throw new BusinessException(ErrorCode.CONTRACT_NOT_FOUND);
        }

        Integer customerId = order.getCustomer().getCustomerId();
        Integer businessId = order.getStore().getBusiness().getBusinessId();
        if (!userId.equals(customerId) && !userId.equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        LocalDateTime expiredAt = order.getDeliveredAt() == null
                ? null
                : order.getDeliveredAt().plusDays(3);

        boolean isWritten = reviewRepository.existsByOrder_OrderIdAndReviewContentIsNotNull(order.getOrderId());
        String status = "ACTIVE";
        if (isWritten) {
            status = reviewRepository.findByOrder_OrderId(order.getOrderId())
                    .map(r -> r.getReviewStatus().name())
                    .orElse("ACTIVE");
        }

        return ReviewContractDetailResponse.builder()
                .contractId(order.getOrderId())
                .orderId(order.getOrderId())
                .storeId(order.getStore().getStoreId())
                .storeName(order.getStore().getStoreName())
                .rewardPool(order.getRewardPool())
                .likeQuota(order.getLikeQuota())
                .reviewStatus(status)
                .isWritten(isWritten)
                .expiredAt(expiredAt)
                .createdAt(order.getDeliveredAt())
                .build();
    }

    @Transactional(readOnly = true)
    public ReviewContractListResponse getReviewContractsForCustomer(Integer customerId, int page, int size) {
        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "deliveredAt"));
        Page<Order> orderPage = orderRepository.findByCustomer_CustomerIdAndReviewContractAgreedIsTrue(customerId, pageRequest);

        List<ReviewContractListItem> items = orderPage.getContent().stream()
                .map(order -> {
                    LocalDateTime expiredAt = order.getDeliveredAt() == null
                            ? null
                            : order.getDeliveredAt().plusDays(3);
                    boolean isWritten = reviewRepository.existsByOrder_OrderIdAndReviewContentIsNotNull(order.getOrderId());
                    return ReviewContractListItem.builder()
                            .contractId(order.getOrderId())
                            .orderId(order.getOrderId())
                            .storeName(order.getStore().getStoreName())
                            .rewardPool(order.getRewardPool())
                            .likeQuota(order.getLikeQuota())
                            .isWritten(isWritten)
                            .expiredAt(expiredAt)
                            .createdAt(order.getDeliveredAt())
                            .build();
                })
                .toList();

        return ReviewContractListResponse.builder()
                .contracts(items)
                .totalCount(orderPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    @Transactional(readOnly = true)
    public StoreReviewContractListResponse getReviewContractsForStore(Integer businessId, Integer storeId,
                                                                       int page, int size) {
        Store store = storeRepository.findByStoreId(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));
        if (!store.getBusiness().getBusinessId().equals(businessId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "deliveredAt"));
        Page<Order> orderPage = orderRepository.findByStore_StoreIdAndReviewContractAgreedIsTrue(storeId, pageRequest);

        List<StoreReviewContractListItem> items = orderPage.getContent().stream()
                .map(order -> {
                    LocalDateTime expiredAt = order.getDeliveredAt() == null
                            ? null
                            : order.getDeliveredAt().plusDays(3);
                    boolean isWritten = reviewRepository.existsByOrder_OrderIdAndReviewContentIsNotNull(order.getOrderId());
                    return StoreReviewContractListItem.builder()
                            .contractId(order.getOrderId())
                            .orderId(order.getOrderId())
                            .customerNickname(order.getCustomer().getNickname())
                            .rewardPool(order.getRewardPool())
                            .likeQuota(order.getLikeQuota())
                            .isWritten(isWritten)
                            .expiredAt(expiredAt)
                            .createdAt(order.getDeliveredAt())
                            .build();
                })
                .toList();

        return StoreReviewContractListResponse.builder()
                .storeId(store.getStoreId())
                .storeName(store.getStoreName())
                .contracts(items)
                .totalCount(orderPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    @Transactional(readOnly = true)
    public ReviewContractOnchainResponse getReviewContractOnchainInfo(Integer userId, Integer contractId) {
        // Try to find by orderId first (new standard)
        Review review = reviewRepository.findDetailByOrderId(contractId).orElse(null);

        // Fallback: If not found by orderId, try finding by reviewId (legacy support)
        if (review == null) {
            review = reviewRepository.findDetailByReviewId(contractId).orElse(null);
        }

        if (review != null) {
            Order order = review.getOrder();
            Integer customerId = order.getCustomer().getCustomerId();
            Integer businessId = order.getStore().getBusiness().getBusinessId();
            if (!userId.equals(customerId) && !userId.equals(businessId)) {
                throw new BusinessException(ErrorCode.FORBIDDEN);
            }
        }

        // Try searching for transaction by the provided contractId (assumed to be orderId in new standard)
        BlockchainTransaction transaction = blockchainTransactionRepository
                .findByTxTypeAndReferenceId(BlockchainTxType.REVIEW_CONTRACT, contractId)
                .orElse(null);

        // Fallback: If not found, and we have a review, try searching by reviewId
        if (transaction == null && review != null) {
            transaction = blockchainTransactionRepository
                    .findByTxTypeAndReferenceId(BlockchainTxType.REVIEW_CONTRACT, review.getReviewId())
                    .orElse(null);
        }

        if (review == null && transaction == null) {
            throw new BusinessException(ErrorCode.CONTRACT_NOT_FOUND);
        }

        return ReviewContractOnchainResponse.builder()
                .contractId(contractId)
                .txHash(transaction != null ? transaction.getTxHash() : null)
                .contractAddress(transaction != null ? transaction.getContractAddress() : null)
                .txType(transaction != null ? transaction.getTxType().name() : null)
                .recordedAt(transaction != null ? transaction.getCreatedAt() : null)
                .build();
    }
}
