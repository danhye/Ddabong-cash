package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.Review;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReviewRepository extends JpaRepository<Review, Integer> {
    boolean existsByOrder_OrderId(Integer orderId);
}