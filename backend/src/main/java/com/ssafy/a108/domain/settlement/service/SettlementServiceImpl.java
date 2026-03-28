package com.ssafy.a108.domain.settlement.service;

import com.ssafy.a108.domain.settlement.entity.Settlement;
import com.ssafy.a108.domain.settlement.repository.SettlementRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

@Service
@RequiredArgsConstructor
public class SettlementServiceImpl implements SettlementService {

    private final SettlementRepository settlementRepository;

    @Override
    @Transactional(readOnly = true)
    public List<Settlement> getSettlementHistory(Integer businessId) {
        return settlementRepository.findByOrder_Store_Business_BusinessIdOrderByCreatedAtDesc(businessId);
    }
}
