package com.ssafy.a108.domain.review.repository;

import com.ssafy.a108.domain.review.entity.StoreReviewCluster;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

public interface StoreReviewClusterRepository extends JpaRepository<StoreReviewCluster, Integer> {

    @Modifying
    @Query("DELETE FROM StoreReviewCluster c WHERE c.store.storeId = :storeId")
    void deleteAllByStoreId(@Param("storeId") Integer storeId);

    /**
     * centroid를 텍스트로 캐스팅해 반환한다.
     * row: [cluster_id(Integer), cluster_label(String), centroid(String)]
     */
    @Query(value = """
            SELECT src.cluster_id, src.cluster_label, src.centroid::text
            FROM store_review_cluster src
            WHERE src.store_id = :storeId
            ORDER BY src.cluster_id
            """, nativeQuery = true)
    List<Object[]> findRawClusterDataByStoreId(@Param("storeId") Integer storeId);

    /**
     * 삽입 후 새로 부여된 PK 목록을 삽입 순서(cluster_id ASC)로 반환한다.
     * saveClusterResults()에서 AI cluster ID → 새 PK 매핑에 사용한다.
     */
    @Query(value = """
            SELECT src.cluster_id
            FROM store_review_cluster src
            WHERE src.store_id = :storeId
            ORDER BY src.cluster_id
            """, nativeQuery = true)
    List<Integer> findClusterIdsByStoreIdOrderByClusterId(@Param("storeId") Integer storeId);

    /**
     * pgvector 타입 centroid를 포함한 네이티브 INSERT.
     * JPA는 vector 타입을 직접 지원하지 않으므로 네이티브 쿼리를 사용한다.
     */
    @Modifying
    @Query(value = """
            INSERT INTO store_review_cluster (store_id, cluster_label, centroid)
            VALUES (:storeId, :clusterLabel, CAST(:centroid AS vector))
            """, nativeQuery = true)
    void insertWithCentroid(
            @Param("storeId") Integer storeId,
            @Param("clusterLabel") String clusterLabel,
            @Param("centroid") String centroid
    );
}
