package com.ssafy.a108.domain.blockchain.service;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.infra.blockchain.ReviewRewardContract;
import com.ssafy.a108.infra.blockchain.RewardTokenContract;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;

@Service
public class BlockchainService {

    private final ReviewRewardContract reviewRewardContract;
    private final RewardTokenContract rewardTokenContract;

    public BlockchainService(ReviewRewardContract reviewRewardContract,
                             RewardTokenContract rewardTokenContract) {
        this.reviewRewardContract = reviewRewardContract;
        this.rewardTokenContract = rewardTokenContract;
    }

    public String recordReviewContract(Review review, Order order, LocalDateTime expiredAt) {
        return reviewRewardContract.recordReviewContract(
                review.getReviewId(),
                order.getOrderId(),
                order.getCustomer().getCustomerId(),
                order.getStore().getStoreId(),
                order.getRewardPool(),
                order.getLikeQuota(),
                expiredAt
        );
    }

    public String getContractAddress() {
        return reviewRewardContract.getContractAddress();
    }

    public String transferRewardToken(String toAddress, Integer amount) {
        return rewardTokenContract.transfer(toAddress, amount);
    }

    public String getRewardTokenAddress() {
        return rewardTokenContract.getTokenAddress();
    }
}
