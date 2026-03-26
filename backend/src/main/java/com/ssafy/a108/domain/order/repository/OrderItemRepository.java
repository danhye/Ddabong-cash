package com.ssafy.a108.domain.order.repository;

import com.ssafy.a108.domain.order.entity.OrderItem;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;

public interface OrderItemRepository extends JpaRepository<OrderItem, Integer> {
    List<OrderItem> findByOrder_OrderId(Integer orderId);
    List<OrderItem> findByOrder_OrderIdIn(List<Integer> orderIds);
}