package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Menu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;

import com.ssafy.a108.domain.store.entity.MenuStatus;

public interface MenuRepository extends JpaRepository<Menu, Integer> {

    // SALE + SOLDOUT 메뉴 조회 (STOP 제외)
    @Query("SELECT m FROM Menu m WHERE m.store.storeId = :storeId " +
            "AND m.menuStatus IN :statuses ORDER BY m.menuId ASC")
    List<Menu> findVisibleMenus(
            @Param("storeId") Integer storeId,
            @Param("statuses") List<MenuStatus> statuses);
}