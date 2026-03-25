package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Store;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface StoreRepository extends JpaRepository<Store, Integer> {
    Optional<Store> findByStoreId(Integer storeId);
}
