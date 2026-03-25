package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.Review;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;

import java.util.List;

public interface ReviewRepository extends JpaRepository<Review, Integer> {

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
}
