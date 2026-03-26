// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ReviewContract {

    event ReviewRecorded(
        uint256 reviewId,
        uint256 orderId,
        uint256 customerId,
        uint256 storeId,
        uint256 rewardPool,
        uint16 likeQuota,
        uint256 expiredAt
    );

    function recordReviewContract(
        uint256 reviewId,
        uint256 orderId,
        uint256 customerId,
        uint256 storeId,
        uint256 rewardPool,
        uint16 likeQuota,
        uint256 expiredAt
    ) external {

        emit ReviewRecorded(
            reviewId,
            orderId,
            customerId,
            storeId,
            rewardPool,
            likeQuota,
            expiredAt
        );
    }
}