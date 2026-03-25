package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Store;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;

import com.ssafy.a108.domain.store.entity.StoreOperate;
import com.ssafy.a108.domain.store.entity.StoreStatus;

public interface StoreRepository extends JpaRepository<Store, Integer> {
    Page<Store> findByStoreStatusAndStoreOperate(StoreStatus storeStatus, StoreOperate storeOperate, Pageable pageable);
}