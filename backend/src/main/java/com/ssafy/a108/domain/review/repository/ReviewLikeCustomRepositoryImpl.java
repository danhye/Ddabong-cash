package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.reward.entity.RewardTransaction;
import com.ssafy.a108.domain.review.dto.ReviewLikeHistoryResponse;
import com.ssafy.a108.domain.review.entity.ReviewLike;
import com.ssafy.a108.domain.reward.entity.RewardType;
import jakarta.persistence.EntityManager;
import jakarta.persistence.TypedQuery;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageImpl;
import org.springframework.data.domain.Pageable;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public class ReviewLikeCustomRepositoryImpl implements ReviewLikeCustomRepository {

    private final EntityManager entityManager;

    public ReviewLikeCustomRepositoryImpl(EntityManager entityManager) {
        this.entityManager = entityManager;
    }

    @Override
    public Page<ReviewLikeHistoryResponse.ReviewLikeHistoryItem> findLikeHistoryByCustomerId(
            Integer customerId, Pageable pageable) {
        String jpql = """
                select new com.ssafy.a108.domain.review.dto.ReviewLikeHistoryResponse$ReviewLikeHistoryItem(
                    rl.reviewLikeId,
                    r.reviewId,
                    s.storeName,
                    r.reviewContent,
                    rt.rewardAmount,
                    rl.createdAt
                )
                from ReviewLike rl
                join rl.review r
                join r.order o
                join o.store s
                left join RewardTransaction rt
                    on rt.reviewLike.reviewLikeId = rl.reviewLikeId
                    and rt.rewardType = :rewardType
                    and rt.customer.customerId = rl.customer.customerId
                where rl.customer.customerId = :customerId
                order by rl.createdAt desc
                """;

        TypedQuery<ReviewLikeHistoryResponse.ReviewLikeHistoryItem> query =
                entityManager.createQuery(jpql, ReviewLikeHistoryResponse.ReviewLikeHistoryItem.class);
        query.setParameter("customerId", customerId);
        query.setParameter("rewardType", RewardType.LIKER);
        query.setFirstResult((int) pageable.getOffset());
        query.setMaxResults(pageable.getPageSize());
        List<ReviewLikeHistoryResponse.ReviewLikeHistoryItem> content = query.getResultList();

        String countJpql = """
                select count(rl)
                from ReviewLike rl
                where rl.customer.customerId = :customerId
                """;
        Long total = entityManager.createQuery(countJpql, Long.class)
                .setParameter("customerId", customerId)
                .getSingleResult();

        return new PageImpl<>(content, pageable, total);
    }
}
