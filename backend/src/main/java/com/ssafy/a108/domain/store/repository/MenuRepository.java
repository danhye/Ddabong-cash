package com.ssafy.a108.domain.store.repository;

import com.ssafy.a108.domain.store.entity.Menu;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

import java.util.List;
import java.util.Optional;

import com.ssafy.a108.domain.store.entity.MenuStatus;

public interface MenuRepository extends JpaRepository<Menu, Integer> {

    // SALE + SOLDOUT 메뉴 조회 (STOP 제외)
    @Query("SELECT m FROM Menu m WHERE m.store.storeId = :storeId " +
            "AND m.menuStatus IN :statuses ORDER BY m.menuId ASC")
    List<Menu> findVisibleMenus(
            @Param("storeId") Integer storeId,
            @Param("statuses") List<MenuStatus> statuses);

    // 점주용: 가게의 전체 메뉴 목록 조회 (STOP 포함)
    List<Menu> findByStore_StoreIdOrderByMenuIdAsc(Integer storeId);

    // 점주용: 가게의 특정 상태 메뉴 목록 조회
    List<Menu> findByStore_StoreIdAndMenuStatusOrderByMenuIdAsc(Integer storeId, MenuStatus menuStatus);

    // 점주용: 특정 가게의 단건 메뉴 조회
    Optional<Menu> findByMenuIdAndStore_StoreId(Integer menuId, Integer storeId);
}