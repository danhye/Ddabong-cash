package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.ReviewAnalysisDetail;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ReviewAnalysisDetailRepository extends JpaRepository<ReviewAnalysisDetail, Integer> {

    @Modifying
    @Query("""
            DELETE FROM ReviewAnalysisDetail d
            WHERE d.review.reviewId IN (
                SELECT r.reviewId
                FROM Review r
                JOIN r.order o
                JOIN o.store s
                WHERE s.storeId = :storeId
            )
            """)
    void deleteAllByStoreId(@Param("storeId") Integer storeId);

    @Query("""
            SELECT d FROM ReviewAnalysisDetail d
            JOIN FETCH d.review r
            JOIN r.order o
            JOIN o.store s
            WHERE s.storeId = :storeId
            """)
    List<ReviewAnalysisDetail> findAllByStoreId(@Param("storeId") Integer storeId);
}
