package com.ssafy.a108.domain.settlement.repository;

import com.ssafy.a108.domain.settlement.entity.Settlement;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.List;
import java.util.Optional;

public interface SettlementRepository extends JpaRepository<Settlement, Integer> {
    Optional<Settlement> findByOrder_OrderId(Integer orderId);
    
    // For store owner settlement history
    List<Settlement> findByOrder_Store_Business_BusinessIdOrderByCreatedAtDesc(Integer businessId);
}
