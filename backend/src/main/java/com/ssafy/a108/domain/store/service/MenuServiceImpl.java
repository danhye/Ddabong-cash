package com.ssafy.a108.domain.store.service;

import com.ssafy.a108.domain.store.dto.request.MenuCreateRequest;
import com.ssafy.a108.domain.store.dto.response.MenuResponse;
import com.ssafy.a108.domain.store.entity.Menu;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.repository.MenuRepository;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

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

        // 요청자가 해당 가게의 점주인지 검증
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
}
