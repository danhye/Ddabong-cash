package com.ssafy.a108.domain.order.repository;

import com.ssafy.a108.domain.order.entity.Order;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

public interface OrderRepository extends JpaRepository<Order, Integer> {
    Page<Order> findByCustomer_CustomerId(Integer customerId, Pageable pageable);
}