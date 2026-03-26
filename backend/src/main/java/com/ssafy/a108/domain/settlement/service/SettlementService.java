package com.ssafy.a108.domain.settlement.service;

import com.ssafy.a108.domain.settlement.dto.SettlementResponse;
import com.ssafy.a108.domain.settlement.dto.SettlementSummaryResponse;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.store.repository.StoreRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Service
public class SettlementService {

    private final SettlementRepository settlementRepository;
    private final StoreRepository storeRepository;

    public SettlementService(SettlementRepository settlementRepository,
                             StoreRepository storeRepository) {
        this.settlementRepository = settlementRepository;
        this.storeRepository = storeRepository;
    }

    @Transactional(readOnly = true)
    public SettlementSummaryResponse getRewardSummary(Integer businessId, Integer storeId,
                                                      int page, int size) {
        if (storeId != null) {
            Store store = storeRepository.findByStoreId(storeId)
                    .orElseThrow(() -> new BusinessException(ErrorCode.STORE_NOT_FOUND));
            if (!store.getBusiness().getBusinessId().equals(businessId)) {
                throw new BusinessException(ErrorCode.FORBIDDEN);
            }
        }

        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "settledAt"));
        Page<SettlementResponse> resultPage =
                settlementRepository.findSettlementSummary(businessId, storeId, pageRequest);
        Object[] sums = settlementRepository.sumRewardSummary(businessId, storeId);
        Object[] row = sums;
        if (row != null && row.length > 0 && row[0] instanceof Object[]) {
            row = (Object[]) row[0];
        }
        Integer totalRewardPool = row != null && row.length > 0 && row[0] instanceof Number
                ? ((Number) row[0]).intValue() : 0;
        Integer totalRewardPaid = row != null && row.length > 1 && row[1] instanceof Number
                ? ((Number) row[1]).intValue() : 0;
        Integer totalRewardRefunded = row != null && row.length > 2 && row[2] instanceof Number
                ? ((Number) row[2]).intValue() : 0;

        return SettlementSummaryResponse.builder()
                .totalRewardPool(totalRewardPool)
                .totalRewardPaid(totalRewardPaid)
                .totalRewardRefunded(totalRewardRefunded)
                .rewards(resultPage.getContent())
                .totalCount(resultPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }
}
