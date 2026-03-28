package com.ssafy.a108.domain.settlement.service;

import com.ssafy.a108.domain.settlement.entity.Settlement;
import java.util.List;

public interface SettlementService {
    List<Settlement> getSettlementHistory(Integer businessId);
}
