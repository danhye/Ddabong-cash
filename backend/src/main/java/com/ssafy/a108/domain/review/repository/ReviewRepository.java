package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.Review;

import org.springframework.data.jpa.repository.EntityGraph;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import java.util.Optional;

import java.util.List;
import org.springframework.data.repository.query.Param;

public interface ReviewRepository extends JpaRepository<Review, Integer> {

    boolean existsByOrder_OrderId(Integer orderId);
    boolean existsByOrder_OrderIdAndReviewContentIsNotNull(Integer orderId);
    Optional<Review> findByOrder_OrderId(Integer orderId);
    List<Review> findByOrder_OrderIdIn(List<Integer> orderIds);

    @Query("""
            select r from Review r
            join fetch r.order o
            join fetch o.store s
            join fetch o.customer c
            join fetch s.business b
            where r.reviewId = :reviewId
            """)
    Optional<Review> findDetailByReviewId(@Param("reviewId") Integer reviewId);

    @Query("""
            select r from Review r
            join fetch r.order o
            join fetch o.store s
            join fetch o.customer c
            join fetch s.business b
            where o.orderId = :orderId
            """)
    Optional<Review> findDetailByOrderId(@Param("orderId") Integer orderId);

    @EntityGraph(attributePaths = { "order", "order.store", "images" })
    Page<Review> findByOrder_Customer_CustomerId(Integer customerId, Pageable pageable);

    @EntityGraph(attributePaths = { "order", "order.store", "images" })
    Page<Review> findByOrder_Customer_CustomerIdAndReviewContentNot(Integer customerId, String reviewContent,
            Pageable pageable);


    Page<Review> findByOrder_Store_StoreIdAndReviewContentIsNotNullAndReviewContentNot(
            Integer storeId, String reviewContent, Pageable pageable);

    @Query("""
            select r
            from Review r
            join fetch r.order o
            join fetch o.store s
            where s.storeId = :storeId
              and r.isAnalyzed = false
            order by r.reviewId asc
            """)
    List<Review> findAllUnanalyzedByStoreId(Integer storeId);

    @Query("""
            select count(r)
            from Review r
            join r.order o
            join o.store s
            where s.storeId = :storeId
              and r.isAnalyzed = false
            """)
    long countUnanalyzedByStoreId(Integer storeId);

    @Query("""
            select count(r)
            from Review r
            join r.order o
            join o.store s
            where s.storeId = :storeId
            """)
    long countAllByStoreId(Integer storeId);

    @Query("""
            select r
            from Review r
            join fetch r.order o
            join fetch o.store s
            where s.storeId = :storeId
            order by r.reviewId asc
            """)
    List<Review> findAllByStoreId(@Param("storeId") Integer storeId);
}
