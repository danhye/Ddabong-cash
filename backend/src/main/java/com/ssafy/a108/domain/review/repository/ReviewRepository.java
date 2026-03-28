package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.Review;
import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

import java.util.Optional;

public interface ReviewRepository extends JpaRepository<Review, Integer> {
    boolean existsByOrder_OrderId(Integer orderId);
    Optional<Review> findByOrder_OrderId(Integer orderId);

    @Query("""
            select r from Review r
            join fetch r.order o
            join fetch o.store s
            join fetch o.customer c
            join fetch s.business b
            where r.reviewId = :reviewId
            """)
    Optional<Review> findDetailByReviewId(@Param("reviewId") Integer reviewId);

    @EntityGraph(attributePaths = {"order", "order.store"})
    Page<Review> findByOrder_Customer_CustomerId(Integer customerId, Pageable pageable);

    @EntityGraph(attributePaths = {"order", "order.store"})
    Page<Review> findByOrder_Customer_CustomerIdAndReviewContentNot(Integer customerId, String reviewContent,
                                                                    Pageable pageable);

    @EntityGraph(attributePaths = {"order", "order.customer"})
    Page<Review> findByOrder_Store_StoreId(Integer storeId, Pageable pageable);

    Page<Review> findByOrder_Store_StoreIdAndReviewContentIsNotNullAndReviewContentNot(
            Integer storeId, String reviewContent, Pageable pageable);
}

