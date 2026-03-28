package com.ssafy.a108.domain.order.repository;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import java.time.LocalDateTime;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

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

    @Query("SELECT COALESCE(SUM(o.likeQuota), 0) FROM Order o " +
           "WHERE o.customer.customerId = :customerId " +
           "AND o.orderStatus = 'DELIVERED' " +
           "AND o.reviewContractAgreed = true " +
           "AND o.deliveredAt >= :minDeliveredAt")
    Integer sumActiveLikeQuotaByCustomerId(@Param("customerId") Integer customerId, @Param("minDeliveredAt") LocalDateTime minDeliveredAt);
}