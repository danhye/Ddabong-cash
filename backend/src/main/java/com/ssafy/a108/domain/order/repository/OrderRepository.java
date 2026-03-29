package com.ssafy.a108.domain.order.repository;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Integer> {
        Optional<Order> findByOrderId(Integer orderId);

        Optional<Order> findByOrderIdAndCustomer_CustomerId(Integer orderId, Integer customerId);

        Page<Order> findByCustomer_CustomerId(Integer customerId, Pageable pageable);

        @Query("""
                        select o from Order o
                        join fetch o.store s
                        join fetch o.customer c
                        where s.business.businessId = :businessId
                          and (:storeId is null or s.storeId = :storeId)
                          and (:status is null or o.orderStatus = :status)
                        """)
        Page<Order> findByBusinessId(
                        @Param("businessId") Integer businessId,
                        @Param("storeId") Integer storeId,
                        @Param("status") OrderStatus status,
                        Pageable pageable);

        @Query("""
                        select o from Order o
                        join fetch o.store s
                        join fetch s.business b
                        join fetch o.customer c
                        where o.orderId = :orderId
                        """)
        Optional<Order> findByOrderIdWithDetails(@Param("orderId") Integer orderId);

        @Query("""
                        select o from Order o
                        join fetch o.store s
                        join fetch s.business b
                        where o.orderStatus = 'DELIVERED'
                          and o.reviewContractAgreed = true
                          and o.deliveredAt < :cutoff
                          and not exists (
                              select s2 from Settlement s2
                              where s2.order.orderId = o.orderId
                          )
                        """)
        List<Order> findSettlementTargets(
                        @Param("cutoff") LocalDateTime cutoff);

        @Query(value = """
                        SELECT * FROM orders o
                        WHERE o.store_id = :storeId
                          AND o.customer_id = :customerId
                          AND o.order_status = 'DELIVERED'
                          AND o.review_contract_agreed = true
                          AND o.delivered_at >= :cutoff
                        ORDER BY o.delivered_at DESC
                        LIMIT 1
                        """, nativeQuery = true)
        Optional<Order> findLikeableOrder(
                        @Param("storeId") Integer storeId,
                        @Param("customerId") Integer customerId,
                        @Param("cutoff") LocalDateTime cutoff);

        @Query("SELECT COALESCE(SUM(o.likeQuota), 0) FROM Order o " +
                        "WHERE o.customer.customerId = :customerId " +
                        "AND o.orderStatus = 'DELIVERED' " +
                        "AND o.reviewContractAgreed = true " +
                        "AND o.deliveredAt >= :minDeliveredAt")
        Integer sumActiveLikeQuotaByCustomerId(
                        @Param("customerId") Integer customerId,
                        @Param("minDeliveredAt") LocalDateTime minDeliveredAt);

        Page<Order> findByCustomer_CustomerIdAndReviewContractAgreedIsTrue(Integer customerId, Pageable pageable);

        Page<Order> findByStore_StoreIdAndReviewContractAgreedIsTrue(Integer storeId, Pageable pageable);
}