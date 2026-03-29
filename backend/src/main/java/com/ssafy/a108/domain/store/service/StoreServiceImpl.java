package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.response.MenuListResponse;
import com.ssafy.a108.domain.store.dto.response.StoreDetailResponse;
import com.ssafy.a108.domain.store.dto.response.StoreListResponse;
import com.ssafy.a108.domain.store.entity.*;
import com.ssafy.a108.domain.store.repository.MenuRepository;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.stream.Collectors;

@Service
@RequiredArgsConstructor
@Transactional(readOnly = true)
public class StoreServiceImpl implements StoreService {

    private final StoreRepository storeRepository;
    private final MenuRepository menuRepository;

    // 가게 목록 조회 (전체 조회로 변경)
    @Override
    public StoreListResponse getStores(String keyword) {
        List<Store> stores;
        if (keyword != null && !keyword.trim().isEmpty()) {
            stores = storeRepository.searchStoresAll(StoreOperate.ACTIVE, keyword);
        } else {
            stores = storeRepository.findByStoreOperateOrderByStoreIdDesc(StoreOperate.ACTIVE);
        }

        List<StoreListResponse.StoreInfo> storeInfos = stores.stream()
                .map(store -> StoreListResponse.StoreInfo.builder()
                        .storeId(store.getStoreId())
                        .storeName(store.getStoreName())
                        .storeImage(store.getStoreImage())
                        .storeDefaultAddress(store.getStoreDefaultAddress())
                        .storeStatus(store.getStoreStatus().name()) // ← OPEN/CLOSED
                        .storeCategory(store.getStoreCategory())
                        .storeRewardAmount(store.getStoreRewardAmount())
                        .build())
                .collect(Collectors.toList());

        return StoreListResponse.builder()
                .stores(storeInfos)
                .totalCount((long) storeInfos.size())
                .build();
    }

    // 가게 상세 조회
    @Override
    public StoreDetailResponse getStoreDetail(Integer storeId) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!StoreOperate.ACTIVE.equals(store.getStoreOperate())) {
            throw new BusinessException(ErrorCode.STORE_NOT_FOUND);
        }

        String rewardDesc = "1만원 주문 시 "
                + store.getStoreRewardAmount() + "토큰 적립 기회";

        return StoreDetailResponse.builder()
                .storeId(store.getStoreId())
                .storeName(store.getStoreName())
                .storeImage(store.getStoreImage())
                .storeTel(store.getStoreTel1() + "-"
                        + store.getStoreTel2() + "-"
                        + store.getStoreTel3())
                .storeDefaultAddress(store.getStoreDefaultAddress())
                .storeDetailAddress(store.getStoreDetailAddress())
                .storeStatus(store.getStoreStatus().name())
                .storeCategory(store.getStoreCategory())
                .storeRewardAmount(store.getStoreRewardAmount())
                .rewardDescription(rewardDesc)
                .build();
    }

    // 가게 메뉴 목록 조회
    @Override
    public MenuListResponse getStoreMenus(Integer storeId) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!StoreOperate.ACTIVE.equals(store.getStoreOperate())) {
            throw new BusinessException(ErrorCode.STORE_NOT_FOUND);
        }

        List<Menu> menus = menuRepository.findVisibleMenus(
                storeId,
                List.of(MenuStatus.SALE, MenuStatus.SOLDOUT)
        );

        List<MenuListResponse.MenuInfo> menuInfos = menus.stream()
                .map(menu -> MenuListResponse.MenuInfo.builder()
                        .menuId(menu.getMenuId())
                        .menuName(menu.getMenuName())
                        .menuImage(menu.getMenuImage())
                        .price(menu.getPrice())
                        .menuStatus(menu.getMenuStatus().name())
                        .build())
                .collect(Collectors.toList());

        return MenuListResponse.builder()
                .storeId(store.getStoreId())
                .storeName(store.getStoreName())
                .storeRewardAmount(store.getStoreRewardAmount())
                .menus(menuInfos)
                .build();
    }

    // 내 가게 목록 조회
    @Override
    public StoreListResponse getMyStores(Integer businessId) {
        List<Store> stores = storeRepository.findMyStores(businessId, StoreOperate.ACTIVE);

        List<StoreListResponse.StoreInfo> storeInfos = stores.stream()
                .map(store -> {
                    String rewardDesc = "주문 1만원당 " + store.getStoreRewardAmount() + "원 적립";
                    return StoreListResponse.StoreInfo.builder()
                            .storeId(store.getStoreId())
                            .storeName(store.getStoreName())
                            .storeImage(store.getStoreImage())
                            .storeDefaultAddress(store.getStoreDefaultAddress())
                            .storeStatus(store.getStoreStatus().name())
                            .storeCategory(store.getStoreCategory())
                            .storeRewardAmount(store.getStoreRewardAmount())
                            .rewardDescription(rewardDesc)
                            .build();
                })
                .collect(Collectors.toList());

        return StoreListResponse.builder()
                .stores(storeInfos)
                .totalCount((long) storeInfos.size())
                .build();
    }
}
