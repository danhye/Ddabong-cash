package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.ReviewImage;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ReviewImageRepository extends JpaRepository<ReviewImage, Integer> {
    java.util.List<ReviewImage> findByReview_ReviewIdOrderBySortOrderAsc(Integer reviewId);
}
