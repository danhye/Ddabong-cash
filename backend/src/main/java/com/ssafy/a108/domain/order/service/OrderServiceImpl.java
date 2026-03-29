package com.ssafy.a108.domain.order.service;

import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import com.ssafy.a108.domain.blockchain.repository.BlockchainTransactionRepository;
import com.ssafy.a108.domain.blockchain.service.BlockchainService;
import com.ssafy.a108.domain.order.dto.request.CreateOrderRequest;
import com.ssafy.a108.domain.order.dto.request.OrderItemRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateOrderStatusRequest;
import com.ssafy.a108.domain.order.dto.request.UpdateReviewContractRequest;
import com.ssafy.a108.domain.order.dto.response.*;
import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderItem;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderItemRepository;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.repository.ReviewLikeRepository;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import com.ssafy.a108.domain.store.entity.Menu;
import com.ssafy.a108.domain.store.entity.MenuStatus;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreOperate;
import com.ssafy.a108.domain.store.repository.MenuRepository;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.domain.user.repository.CustomerRepository;
import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletTransaction;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import com.ssafy.a108.domain.wallet.repository.WalletRepository;
import com.ssafy.a108.domain.wallet.repository.WalletTransactionRepository;
import com.ssafy.a108.global.client.SsafyApiClient;
import com.ssafy.a108.global.config.SsafyApiProperties;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisService;
import lombok.RequiredArgsConstructor;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Pageable;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
@Slf4j
public class OrderServiceImpl implements OrderService {

        private final OrderRepository orderRepository;
        private final OrderItemRepository orderItemRepository;
        private final StoreRepository storeRepository;
        private final MenuRepository menuRepository;
        private final CustomerRepository customerRepository;
        private final ReviewRepository reviewRepository;
        private final ReviewLikeRepository reviewLikeRepository;
        private final SettlementRepository settlementRepository;
        private final SsafyApiClient ssafyApiClient;
        private final SsafyApiProperties ssafyApiProperties;
        private final WalletRepository walletRepository;
        private final WalletTransactionRepository walletTransactionRepository;
        private final BlockchainService blockchainService;
        private final BlockchainTransactionRepository blockchainTransactionRepository;
        private final RedisService redisService;

        // 주문 생성
        @Override
        @Transactional
        public OrderResponse createOrder(Integer customerId,
                        CreateOrderRequest request) {

                Customer customer = customerRepository.findById(customerId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.USER_NOT_FOUND));

                Store store = storeRepository.findById(request.getStoreId())
                                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

                // 폐업한 가게 주문 불가
                if (store.getStoreOperate() != StoreOperate.ACTIVE) {
                        throw new BusinessException(ErrorCode.STORE_NOT_FOUND);
                }

                // 주문 금액 계산 + 메뉴 유효성 검증
                int totalAmount = 0;
                List<Menu> validMenus = new ArrayList<>();
                List<Integer> quantities = new ArrayList<>();

                for (OrderItemRequest itemReq : request.getOrderItems()) {
                        Menu menu = menuRepository.findById(itemReq.getMenuId())
                                        .orElseThrow(() -> new BusinessException(ErrorCode.MENU_NOT_FOUND));

                        // 해당 가게의 메뉴인지 확인
                        if (!menu.getStore().getStoreId().equals(store.getStoreId())) {
                                throw new BusinessException(ErrorCode.MENU_NOT_FOUND);
                        }

                        // SALE 상태 메뉴만 주문 가능
                        if (menu.getMenuStatus() != MenuStatus.SALE) {
                                throw new BusinessException(ErrorCode.MENU_NOT_AVAILABLE);
                        }

                        totalAmount += menu.getPrice() * itemReq.getQuantity();
                        validMenus.add(menu);
                        quantities.add(itemReq.getQuantity());
                }

                // likeQuota, rewardPool 계산
                short likeQuota = (short) Math.floor(totalAmount / 10000.0);
                int rewardPool = (totalAmount >= 10000)
                                ? (likeQuota * request.getStoreRewardAmount())
                                : 0;

                // Order 저장
                Order order = Order.builder()
                                .customer(customer)
                                .store(store)
                                .orderAmount(totalAmount)
                                .rewardPool(rewardPool)
                                .likeQuota(Boolean.TRUE.equals(request.getReviewContractAgreed()) ? likeQuota : 0)
                                .reviewContractAgreed(request.getReviewContractAgreed())
                                .build();
                orderRepository.save(order);

                // OrderItem 저장
                List<OrderItem> orderItems = new ArrayList<>();
                for (int i = 0; i < validMenus.size(); i++) {
                        OrderItem orderItem = OrderItem.builder()
                                        .order(order)
                                        .menu(validMenus.get(i))
                                        .quantity(quantities.get(i).shortValue())
                                        .build();
                        orderItems.add(orderItem);
                }
                orderItemRepository.saveAll(orderItems);

                return OrderResponse.of(order, orderItems);
        }

        // 주문 상태 변경 (사업자)
        @Override
        @Transactional
        public OrderStatusResponse updateOrderStatus(Integer orderId,
                        UpdateOrderStatusRequest request) {

                Order order = orderRepository.findById(orderId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                // 이미 완료/취소된 주문은 상태 변경 불가
                if (order.getOrderStatus() == OrderStatus.DELIVERED
                                || order.getOrderStatus() == OrderStatus.CANCELLED) {
                        throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION);
                }

                // DELIVERED, CANCELLED 또는 CONFIRMED만 허용
                OrderStatus newStatus;
                try {
                        newStatus = OrderStatus.valueOf(request.getOrderStatus());
                } catch (IllegalArgumentException e) {
                        throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION);
                }

                if (newStatus != OrderStatus.DELIVERED
                                && newStatus != OrderStatus.CANCELLED
                                && newStatus != OrderStatus.CONFIRMED) {
                        throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION);
                }

                if (newStatus == OrderStatus.DELIVERED) {
                        // CONFIRMED 상태에서만 배달 완료 가능 (비즈니스 로직 일관성)
                        if (order.getOrderStatus() != OrderStatus.CONFIRMED) {
                                throw new BusinessException(ErrorCode.INVALID_STATUS_TRANSITION,
                                                "주문 확정 후에만 배달 완료가 가능합니다.");
                        }
                        order.deliver();
                        // 리뷰 이벤트 동의 여부에 따라
                        if (Boolean.TRUE.equals(order.getReviewContractAgreed())) { // 동의했다면
                                // 1. 플랫폼 계좌에 (주문금액 - 보상금) 입금
                                int transferAmount = order.getOrderAmount() - order.getRewardPool();
                                ssafyApiClient.deposit(
                                                ssafyApiProperties.getPlatformAccountNo(),
                                                (long) transferAmount,
                                                "DDABONG 주문" + order.getOrderId() + "입금");

                                // 2. 블록체인 - 플랫폼 지갑으로 RVT 토큰 전송
                                blockchainService.transferRewardToken(
                                                ssafyApiProperties.getPlatformWallet(),
                                                order.getRewardPool());

                                // 3. DB 플랫폼 지갑 balance 업데이트
                                Wallet platformWallet = walletRepository
                                                .findById(ssafyApiProperties.getPlatformWalletId())
                                                .orElseThrow(() -> new BusinessException(
                                                                ErrorCode.WALLET_NOT_FOUND));
                                platformWallet.increaseBalance(order.getRewardPool());

                                // 4. wallet_transactions 생성
                                WalletTransaction walletTx = WalletTransaction.builder()
                                                .wallet(platformWallet)
                                                .walletTxType(WalletTxType.FUND)
                                                .txDirection(TxDirection.IN)
                                                .txAmount(order.getRewardPool())
                                                .referenceId(order.getOrderId())
                                                .build();
                                walletTransactionRepository.save(walletTx);

                                // 5. 빈 Review 생성 + 블록체인 계약 기록
                                String lockKey = "lock:review-contract:" + order.getOrderId();
                                String lockValue = UUID.randomUUID().toString();

                                if (redisService.acquireLock(lockKey, lockValue,
                                                Duration.ofSeconds(10))) {
                                        try {
                                                // 블록체인 계약 기록
                                                LocalDateTime expiredAt = order.getDeliveredAt().plusDays(3);
                                                String txHash = blockchainService.recordReviewContract(order,
                                                                expiredAt);

                                                // blockchain_transactions 저장 (orderId 기반)
                                                blockchainTransactionRepository.save(
                                                                BlockchainTransaction.builder()
                                                                                .txHash(txHash)
                                                                                .contractAddress(blockchainService
                                                                                                .getContractAddress())
                                                                                .txType(BlockchainTxType.REVIEW_CONTRACT)
                                                                                .referenceId(order.getOrderId())
                                                                                .build());

                                                log.info("블록체인 계약 기록 완료 - orderId: {}, txHash: {}",
                                                                order.getOrderId(), txHash);

                                        } catch (Exception e) {
                                                log.error("블록체인 계약 기록 실패 - orderId: {}",
                                                                order.getOrderId(), e);
                                        } finally {
                                                redisService.releaseLock(lockKey, lockValue);
                                        }
                                }

                        } else { // 동의하지 않았다면
                                 // 1. 플랫폼 계좌에 전액 입금
                                ssafyApiClient.deposit(
                                                ssafyApiProperties.getPlatformAccountNo(),
                                                (long) order.getOrderAmount(),
                                                "DDABONG 주문" + order.getOrderId() + "입금(리뷰미동의)");

                                // 2. settlement 즉시 생성
                                com.ssafy.a108.domain.business.entity.Business business = order.getStore()
                                                .getBusiness();
                                Settlement settlement = Settlement.builder()
                                                .order(order)
                                                .totalRewardPool(0)
                                                .rewardPaid(0)
                                                .rewardRefunded(0)
                                                .bankCode(business.getBankCode())
                                                .accountNo(business.getAccountNo())
                                                .status("COMPLETED")
                                                .settledAt(LocalDateTime.now())
                                                .build();
                                settlementRepository.save(settlement);
                        }
                } else {
                        order.cancel();
                }

                return OrderStatusResponse.builder()
                                .orderId(order.getOrderId())
                                .orderStatus(order.getOrderStatus().name())
                                .deliveredAt(order.getDeliveredAt())
                                .reviewContractAgreed(order.getReviewContractAgreed())
                                .rewardPool(order.getRewardPool())
                                .likeQuota((int) order.getLikeQuota())
                                .build();
        }

        // 리뷰 계약 동의 (소비자)
        @Override
        @Transactional
        public OrderReviewAgreeResponse agreeReviewContract(Integer customerId,
                        Integer orderId,
                        UpdateReviewContractRequest request) {

                Order order = orderRepository.findById(orderId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                // 본인 주문인지 확인
                if (!order.getCustomer().getCustomerId().equals(customerId)) {
                        throw new BusinessException(ErrorCode.FORBIDDEN);
                }

                // 배달 완료된 주문만 리뷰 계약 가능
                if (order.getOrderStatus() != OrderStatus.DELIVERED) {
                        throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
                }

                // 이미 동의한 경우
                if (Boolean.TRUE.equals(order.getReviewContractAgreed())) {
                        throw new BusinessException(ErrorCode.ALREADY_AGREED);
                }

                // false로 요청한 경우
                if (!request.getReviewContractAgreed()) {
                        throw new BusinessException(ErrorCode.INVALID_REQUEST);
                }

                short likeQuota = (short) Math.floor(order.getOrderAmount() / 10000.0);
                order.agreeReviewContract(likeQuota);

                // 리뷰 계약 동의 시 블록체인 기록만 수행 (Review 엔티티는 작성 시점에 생성)
                LocalDateTime expiredAt = order.getDeliveredAt().plusDays(3);
                String txHash = blockchainService.recordReviewContract(order, expiredAt);

                blockchainTransactionRepository.save(
                                BlockchainTransaction.builder()
                                                .txHash(txHash)
                                                .contractAddress(blockchainService.getContractAddress())
                                                .txType(BlockchainTxType.REVIEW_CONTRACT)
                                                .referenceId(order.getOrderId())
                                                .build());

                return OrderReviewAgreeResponse.builder()
                                .orderId(order.getOrderId())
                                .reviewContractAgreed(order.getReviewContractAgreed())
                                .rewardPool(order.getRewardPool())
                                .likeQuota((int) order.getLikeQuota())
                                .updatedAt(order.getUpdatedAt()) // ← Entity updatedAt 사용
                                .build();
        }

        // 리뷰 작성 가능 여부 확인
        @Override
        public OrderWritableResponse checkReviewWritable(Integer customerId,
                        Integer orderId) {

                Order order = orderRepository.findById(orderId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                // 본인 주문인지 확인
                if (!order.getCustomer().getCustomerId().equals(customerId)) {
                        throw new BusinessException(ErrorCode.FORBIDDEN);
                }

                boolean writable = true;
                String reason = null;

                if (order.getOrderStatus() != OrderStatus.DELIVERED
                                || order.getDeliveredAt() == null) {
                        writable = false;
                        reason = "NOT_DELIVERED";
                } else if (LocalDateTime.now().isAfter(
                                order.getDeliveredAt().plusDays(3))) {
                        writable = false;
                        reason = "EXPIRED";
                }

                boolean alreadyWritten = reviewRepository
                                .existsByOrder_OrderIdAndReviewContentIsNotNull(orderId);
                if (alreadyWritten) {
                        writable = false;
                        reason = "ALREADY_WRITTEN";
                }

                LocalDateTime expiredAt = (order.getDeliveredAt() != null)
                                ? order.getDeliveredAt().plusDays(3)
                                : null;

                return OrderWritableResponse.builder()
                                .orderId(order.getOrderId())
                                .writable(writable)
                                .reason(reason)
                                .deliveredAt(order.getDeliveredAt())
                                .expiredAt(expiredAt)
                                .reviewContractAgreed(order.getReviewContractAgreed())
                                .alreadyWritten(alreadyWritten)
                                .build();
        }

        // 소비자 주문 목록 조회
        @Override
        public OrderListResponse getCustomerOrders(Integer customerId,
                        int page, int size) {

                Pageable pageable = PageRequest.of(
                                page, size, Sort.by(Sort.Direction.DESC, "createdAt"));

                Page<Order> orderPage = orderRepository
                                .findByCustomer_CustomerId(customerId, pageable);

                log.info("DEBUG: getCustomerOrders - Fetched {} orders for customerId: {}",
                                orderPage.getContent().size(), customerId);
                orderPage.getContent().forEach(o -> log.info("DEBUG: OrderId: {}, Status: {}, Store: {}",
                                o.getOrderId(), o.getOrderStatus(), o.getStore().getStoreName()));

                List<Integer> orderIds = orderPage.getContent().stream()
                                .map(Order::getOrderId)
                                .collect(Collectors.toList());

                // 해당 고객이 작성 완료한(내용이 있는) 리뷰의 주문 ID 목록 조회
                List<Integer> reviewedOrderIds = reviewRepository.findByOrder_OrderIdIn(orderIds).stream()
                                .filter(r -> r.getReviewContent() != null && !r.getReviewContent().isBlank())
                                .map(r -> r.getOrder().getOrderId())
                                .collect(Collectors.toList());

                LocalDateTime minDeliveredAt = LocalDateTime.now().minusDays(3);
                Integer totalMaxLikes = orderRepository.sumActiveLikeQuotaByCustomerId(customerId, minDeliveredAt);
                long totalUsedLikes = reviewLikeRepository.countUsedLikesByCustomerId(customerId, minDeliveredAt);
                int totalLikesValue = (int) (totalMaxLikes - totalUsedLikes);

                // Fetch used counts for the orders on the current page
                List<Object[]> usedCountList = reviewLikeRepository.countByOrderIds(orderIds);
                java.util.Map<Integer, Long> usedCountMap = usedCountList.stream()
                                .collect(Collectors.toMap(
                                                arr -> ((Number) arr[0]).intValue(),
                                                arr -> ((Number) arr[1]).longValue()));

                List<OrderListResponse.OrderSummaryInfo> orders = orderPage
                                .getContent().stream()
                                .map(order -> {
                                        int usedCount = ((Number) usedCountMap.getOrDefault(order.getOrderId(), 0L)).intValue();
                                        int remainingQuota = Math.max(0, order.getLikeQuota() - usedCount);

                                        return OrderListResponse.OrderSummaryInfo.builder()
                                                        .orderId(order.getOrderId())
                                                        .storeId(order.getStore() != null ? order.getStore().getStoreId() : null)
                                                        .storeName(order.getStore() != null ? order.getStore().getStoreName() : "")
                                                        .storeImage(order.getStore() != null ? order.getStore().getStoreImage() : null)
                                                        .orderAmount(order.getOrderAmount())
                                                        .orderStatus(order.getOrderStatus().name())
                                                        .reviewContractAgreed(order.getReviewContractAgreed())
                                                        .rewardPool(order.getRewardPool())
                                                        .likeQuota(remainingQuota)
                                                        .createdAt(order.getCreatedAt())
                                                        .deliveredAt(order.getDeliveredAt())
                                                        .isReviewed(reviewedOrderIds.contains(order.getOrderId()))
                                                        .build();
                                })
                                .collect(Collectors.toList());

                return OrderListResponse.builder()
                                .orders(orders)
                                .totalCount(orderPage.getTotalElements())
                                .totalLikes(totalLikesValue)
                                .page(page)
                                .size(size)
                                .build();
        }

        // 주문 상세 조회 (소비자)
        @Override
        public OrderDetailResponse getOrderDetail(Integer customerId,
                        Integer orderId) {

                Order order = orderRepository.findById(orderId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                // 본인 주문인지 확인
                if (!order.getCustomer().getCustomerId().equals(customerId)) {
                        throw new BusinessException(ErrorCode.FORBIDDEN);
                }

                List<OrderItem> items = orderItemRepository
                                .findByOrder_OrderId(orderId);

                List<OrderResponse.OrderItemInfo> itemInfos = items.stream()
                                .map(item -> OrderResponse.OrderItemInfo.builder()
                                                .menuId(item.getMenu() != null ? item.getMenu().getMenuId() : null)
                                                .menuName(item.getMenu() != null ? item.getMenu().getMenuName() : "")
                                                .menuImage(item.getMenu() != null ? item.getMenu().getMenuImage() : null)
                                                .price(item.getMenu() != null ? item.getMenu().getPrice() : 0)
                                                .quantity(item.getQuantity())
                                                .build())
                                .collect(Collectors.toList());

                boolean isReviewed = reviewRepository.findByOrder_OrderId(orderId)
                                .map(review -> review.getReviewContent() != null
                                                && !review.getReviewContent().isBlank())
                                .orElse(false);

                return OrderDetailResponse.builder()
                                .orderId(order.getOrderId())
                                .storeId(order.getStore() != null ? order.getStore().getStoreId() : null)
                                .storeName(order.getStore() != null ? order.getStore().getStoreName() : "")
                                .storeImage(order.getStore() != null ? order.getStore().getStoreImage() : null)
                                .orderAmount(order.getOrderAmount())
                                .orderStatus(order.getOrderStatus().name())
                                .reviewContractAgreed(order.getReviewContractAgreed())
                                .rewardPool(order.getRewardPool())
                                .likeQuota(Math.max(0, (int) order.getLikeQuota()
                                                - (int) reviewLikeRepository.countByOrder_OrderId(orderId)))
                                .deliveredAt(order.getDeliveredAt())
                                .createdAt(order.getCreatedAt())
                                .isReviewed(isReviewed)
                                .orderItems(itemInfos)
                                .likeExpiredAt(order.getDeliveredAt() != null
                                                ? order.getDeliveredAt().plusDays(3)
                                                : null)
                                .build();
        }

        // 주문 정산 조회 (사업자)
        @Override
        public OrderSettlementResponse getOrderSettlement(Integer businessId,
                        Integer orderId) {

                log.info("=== getOrderSettlement 시작 ===");
                log.info("요청 businessId: {}", businessId);
                log.info("요청 orderId: {}", orderId);

                Order order = orderRepository.findById(orderId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                log.info("주문의 store business_id: {}",
                                order.getStore().getBusiness().getBusinessId());
                log.info("businessId 타입: {}", businessId.getClass().getName());
                log.info("store business_id 타입: {}",
                                order.getStore().getBusiness().getBusinessId().getClass().getName());
                log.info("equals 결과: {}",
                                order.getStore().getBusiness().getBusinessId().equals(businessId));

                // 해당 가게의 사업자인지 확인
                if (!order.getStore().getBusiness().getBusinessId()
                                .equals(businessId)) {
                        throw new BusinessException(ErrorCode.FORBIDDEN);
                }

                Settlement settlement = settlementRepository
                                .findByOrder_OrderId(orderId)
                                .orElseThrow(() -> new BusinessException(
                                                ErrorCode.SETTLEMENT_NOT_FOUND));

                return OrderSettlementResponse.builder()
                                .settlementsId(settlement.getSettlementsId())
                                .orderId(order.getOrderId())
                                .totalRewardPool(settlement.getTotalRewardPool())
                                .rewardPaid(settlement.getRewardPaid())
                                .rewardRefunded(settlement.getRewardRefunded())
                                .settledAt(settlement.getSettledAt())
                                .build();
        }
}