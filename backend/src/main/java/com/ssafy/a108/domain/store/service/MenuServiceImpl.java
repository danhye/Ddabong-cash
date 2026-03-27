package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.request.MenuCreateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuStatusUpdateRequest;
import com.ssafy.a108.domain.store.dto.request.MenuUpdateRequest;
import com.ssafy.a108.domain.store.dto.response.MenuResponse;
import com.ssafy.a108.domain.store.entity.Menu;
import com.ssafy.a108.domain.store.entity.MenuStatus;
import com.ssafy.a108.domain.store.entity.Store;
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
public class MenuServiceImpl implements MenuService {

    private final StoreRepository storeRepository;
    private final MenuRepository menuRepository;

    @Override
    @Transactional
    public MenuResponse createMenu(Integer userId, Integer storeId, MenuCreateRequest request) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        Menu menu = Menu.builder()
                .store(store)
                .menuName(request.getMenuName())
                .menuImage(request.getMenuImage())
                .price(request.getPrice())
                .build();

        Menu savedMenu = menuRepository.save(menu);
        return new MenuResponse(savedMenu);
    }

    @Override
    @Transactional(readOnly = true)
    public List<MenuResponse> getMenus(Integer userId, Integer storeId, String status) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        List<Menu> menus;
        if (status != null && !status.isBlank()) {
            MenuStatus menuStatus;
            try {
                menuStatus = MenuStatus.valueOf(status.toUpperCase());
            } catch (IllegalArgumentException e) {
                throw new BusinessException(ErrorCode.INVALID_REQUEST);
            }
            menus = menuRepository.findByStore_StoreIdAndMenuStatusOrderByMenuIdAsc(storeId, menuStatus);
        } else {
            menus = menuRepository.findByStore_StoreIdOrderByMenuIdAsc(storeId);
        }

        return menus.stream()
                .map(MenuResponse::new)
                .collect(Collectors.toList());
    }

    @Override
    @Transactional(readOnly = true)
    public MenuResponse getMenu(Integer userId, Integer storeId, Integer menuId) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        Menu menu = menuRepository.findByMenuIdAndStore_StoreId(menuId, storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_NOT_FOUND));

        return new MenuResponse(menu);
    }

    @Override
    @Transactional
    public MenuResponse updateMenu(Integer userId, Integer storeId, Integer menuId, MenuUpdateRequest request) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        Menu menu = menuRepository.findByMenuIdAndStore_StoreId(menuId, storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_NOT_FOUND));

        menu.update(request.getMenuName(), request.getMenuImage(), request.getPrice());
        return new MenuResponse(menu);
    }

    @Override
    @Transactional
    public MenuResponse updateMenuStatus(Integer userId, Integer storeId, Integer menuId, MenuStatusUpdateRequest request) {
        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));

        if (!store.getBusiness().getBusinessId().equals(userId)) {
            throw new BusinessException(ErrorCode.FORBIDDEN);
        }

        Menu menu = menuRepository.findByMenuIdAndStore_StoreId(menuId, storeId)
                .orElseThrow(() -> new BusinessException(ErrorCode.MENU_NOT_FOUND));

        MenuStatus menuStatus;
        try {
            menuStatus = MenuStatus.valueOf(request.getMenuStatus().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }

        menu.updateStatus(menuStatus);
        return new MenuResponse(menu);
    }
}
