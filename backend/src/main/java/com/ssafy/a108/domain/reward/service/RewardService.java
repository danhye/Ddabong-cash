package com.ssafy.a108.domain.reward.service;

import com.ssafy.a108.domain.reward.dto.RewardHistoryResponse;
import com.ssafy.a108.domain.reward.dto.RewardTransactionResponse;
import com.ssafy.a108.domain.reward.entity.RewardType;
import com.ssafy.a108.domain.reward.repository.RewardTransactionRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.extern.slf4j.Slf4j;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

@Slf4j
@Service
public class RewardService {

    private final RewardTransactionRepository rewardTransactionRepository;

    public RewardService(RewardTransactionRepository rewardTransactionRepository) {
        this.rewardTransactionRepository = rewardTransactionRepository;
    }

    @Transactional(readOnly = true)
    public RewardHistoryResponse getRewardHistory(Integer customerId, String rewardType,
                                                  int page, int size) {
        log.info("DEBUG: getRewardHistory - customerId: {}, rewardType: {}", customerId, rewardType);
        RewardType parsedType = parseRewardType(rewardType);
        PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
        Page<RewardTransactionResponse> rewardPage =
                rewardTransactionRepository.findRewardHistory(customerId, parsedType, pageRequest);
        
        Integer totalReward = rewardTransactionRepository.sumRewardAmount(customerId, parsedType);
        log.info("DEBUG: getRewardHistory - totalReward: {}, count: {}", totalReward, rewardPage.getTotalElements());

        return RewardHistoryResponse.builder()
                .totalReward(totalReward)
                .rewards(rewardPage.getContent())
                .totalCount(rewardPage.getTotalElements())
                .page(page)
                .size(size)
                .build();
    }

    private RewardType parseRewardType(String rewardType) {
        if (rewardType == null || rewardType.isBlank()) {
            return null;
        }
        try {
            return RewardType.valueOf(rewardType.trim().toUpperCase());
        } catch (IllegalArgumentException e) {
            throw new BusinessException(ErrorCode.INVALID_REWARD_TYPE);
        }
    }
}
