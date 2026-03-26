package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.ReviewLike;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ReviewLikeRepository extends JpaRepository<ReviewLike, Integer>, ReviewLikeCustomRepository {
    boolean existsByReview_ReviewIdAndCustomer_CustomerId(Integer reviewId, Integer customerId);
    long countByReview_ReviewId(Integer reviewId);
    long countByOrder_OrderId(Integer orderId);

    @Query("""
            select rl.review.reviewId, count(rl)
            from ReviewLike rl
            where rl.review.reviewId in :reviewIds
            group by rl.review.reviewId
            """)
    List<Object[]> countByReviewIds(@Param("reviewIds") List<Integer> reviewIds);
}
