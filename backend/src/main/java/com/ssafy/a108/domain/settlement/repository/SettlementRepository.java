package com.ssafy.a108.domain.settlement.repository;

import com.ssafy.a108.domain.settlement.dto.SettlementResponse;
import com.ssafy.a108.domain.settlement.entity.Settlement;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.Optional;

public interface SettlementRepository extends JpaRepository<Settlement, Integer> {

    Optional<Settlement> findByOrder_OrderId(Integer orderId);

    @Query(value = """
            select new com.ssafy.a108.domain.settlement.dto.SettlementResponse(
                o.orderId,
                s.storeName,
                se.totalRewardPool,
                se.rewardPaid,
                se.rewardRefunded,
                o.likeQuota,
                (select count(rl) from com.ssafy.a108.domain.review.entity.ReviewLike rl
                    where rl.order.orderId = o.orderId),
                se.settledAt
            )
            from Settlement se
            join se.order o
            join o.store s
            where s.business.businessId = :businessId
              and (:storeId is null or s.storeId = :storeId)
            """,
            countQuery = """
            select count(se)
            from Settlement se
            join se.order o
            join o.store s
            where s.business.businessId = :businessId
              and (:storeId is null or s.storeId = :storeId)
            """)
    Page<SettlementResponse> findSettlementSummary(@Param("businessId") Integer businessId,
                                                   @Param("storeId") Integer storeId,
                                                   Pageable pageable);

    @Query("""
            select coalesce(sum(se.totalRewardPool), 0),
                   coalesce(sum(se.rewardPaid), 0),
                   coalesce(sum(se.rewardRefunded), 0)
            from Settlement se
            join se.order o
            join o.store s
            where s.business.businessId = :businessId
              and (:storeId is null or s.storeId = :storeId)
            """)
    Object[] sumRewardSummary(@Param("businessId") Integer businessId,
                              @Param("storeId") Integer storeId);
}

