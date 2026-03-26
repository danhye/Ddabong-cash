package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Store;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import com.ssafy.a108.domain.store.entity.StoreOperate;
import com.ssafy.a108.domain.store.entity.StoreStatus;
import java.util.Optional;

public interface StoreRepository extends JpaRepository<Store, Integer> {
    Optional<Store> findByStoreId(Integer storeId);

    Page<Store> findByStoreOperate(StoreOperate storeOperate, Pageable pageable);

    @org.springframework.data.jpa.repository.Query("SELECT s FROM Store s WHERE s.storeOperate = :storeOperate AND (s.storeName LIKE %:keyword% OR s.storeCategory LIKE %:keyword%)")
    Page<Store> searchStores(com.ssafy.a108.domain.store.entity.StoreOperate storeOperate, String keyword,
            Pageable pageable);
}
