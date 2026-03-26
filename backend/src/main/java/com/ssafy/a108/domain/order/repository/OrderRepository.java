package com.ssafy.a108.domain.order.repository;

import com.ssafy.a108.domain.order.entity.Order;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.Optional;

public interface OrderRepository extends JpaRepository<Order, Integer> {
    Optional<Order> findByOrderId(Integer orderId);

    Optional<Order> findByOrderIdAndCustomer_CustomerId(Integer orderId, Integer customerId);

    Page<Order> findByCustomer_CustomerId(Integer customerId, Pageable pageable);

}
