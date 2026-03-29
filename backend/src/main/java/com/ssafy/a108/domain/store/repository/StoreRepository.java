package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.entity.StoreOperate;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

public interface StoreRepository extends JpaRepository<Store, Integer> {
    Optional<Store> findByStoreId(Integer storeId);
    Page<Store> findByStoreOperate(StoreOperate storeOperate, Pageable pageable);
    
    // 전체 목록 조회를 위한 메서드 추가
    List<Store> findByStoreOperateOrderByStoreIdDesc(StoreOperate storeOperate);

    @Query("SELECT s FROM Store s JOIN s.business b WHERE b.businessId = :businessId AND s.storeOperate = :storeOperate")
    List<Store> findMyStores(@Param("businessId") Integer businessId, @Param("storeOperate") StoreOperate storeOperate);

    @Query("SELECT s FROM Store s WHERE s.storeOperate = :storeOperate AND (s.storeName LIKE %:keyword% OR s.storeCategory LIKE %:keyword%)")
    Page<Store> searchStores(@Param("storeOperate") StoreOperate storeOperate, @Param("keyword") String keyword, Pageable pageable);

    // 검색 결과 전체 조회를 위한 메서드 추가
    @Query("SELECT s FROM Store s WHERE s.storeOperate = :storeOperate AND (s.storeName LIKE %:keyword% OR s.storeCategory LIKE %:keyword%) ORDER BY s.storeId DESC")
    List<Store> searchStoresAll(@Param("storeOperate") StoreOperate storeOperate, @Param("keyword") String keyword);
}
