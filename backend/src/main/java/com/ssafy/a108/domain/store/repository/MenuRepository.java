package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Menu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

import com.ssafy.a108.domain.store.entity.MenuStatus;

public interface MenuRepository extends JpaRepository<Menu, Integer> {
    @Query("SELECT m FROM Menu m WHERE m.store.storeId = :storeId AND m.menuStatus = :status ORDER BY m.menuId ASC")
    List<Menu> findActiveMenus(@Param("storeId") Integer storeId, @Param("status") MenuStatus status);
}