package com.ssafy.a108.domain.reward.repository;

import com.ssafy.a108.domain.reward.entity.RewardTransaction;
import com.ssafy.a108.domain.reward.entity.RewardType;
import com.ssafy.a108.domain.reward.dto.RewardTransactionResponse;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface RewardTransactionRepository extends JpaRepository<RewardTransaction, Integer> {
    @Query("""
            select new com.ssafy.a108.domain.reward.dto.RewardTransactionResponse(
                rt.rewardTransactionId,
                rt.rewardType,
                rt.rewardAmount,
                s.storeName,
                r.reviewId,
                o.orderId,
                rt.createdAt
            )
            from RewardTransaction rt
            left join rt.review r
            left join r.order o
            left join o.store s
            where rt.customer.customerId = :customerId
              and (:rewardType is null or rt.rewardType = :rewardType)
            """)
    Page<RewardTransactionResponse> findRewardHistory(@Param("customerId") Integer customerId,
                                                      @Param("rewardType") RewardType rewardType,
                                                      Pageable pageable);

    @Query("""
            select coalesce(sum(rt.rewardAmount), 0)
            from RewardTransaction rt
            where rt.customer.customerId = :customerId
              and (:rewardType is null or rt.rewardType = :rewardType)
            """)
    Integer sumRewardAmount(@Param("customerId") Integer customerId,
                            @Param("rewardType") RewardType rewardType);
}
