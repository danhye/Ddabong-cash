package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.ReviewAnalysisVector;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface ReviewAnalysisVectorRepository extends JpaRepository<ReviewAnalysisVector, Integer> {

    @Modifying
    @Query("""
            DELETE FROM ReviewAnalysisVector v
            WHERE v.review.reviewId IN (
                SELECT r.reviewId
                FROM Review r
                JOIN r.order o
                JOIN o.store s
                WHERE s.storeId = :storeId
            )
            """)
    void deleteAllByStoreId(@Param("storeId") Integer storeId);

    @Query("""
            select v
            from ReviewAnalysisVector v
            join v.review r
            join r.order o
            join o.store s
            where s.storeId = :storeId
            """)
    List<ReviewAnalysisVector> findAllByStoreId(@Param("storeId") Integer storeId);

    /**
     * pgvector 타입 embedding을 native UPDATE로 저장한다.
     * JPA saveAll() 직후 호출되므로 flush가 선행되도록 flushAutomatically = true로 설정한다.
     */
    @Modifying(flushAutomatically = true)
    @Query(value = """
            UPDATE review_analysis_vector
            SET embedding = CAST(:embedding AS vector)
            WHERE review_id = :reviewId
            """, nativeQuery = true)
    void updateEmbedding(@Param("reviewId") Integer reviewId, @Param("embedding") String embedding);
}
