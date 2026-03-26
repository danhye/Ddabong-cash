package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.dto.ReviewLikeHistoryResponse;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ReviewLikeCustomRepository {
    Page<ReviewLikeHistoryResponse.ReviewLikeHistoryItem> findLikeHistoryByCustomerId(
            Integer customerId, Pageable pageable);
}
