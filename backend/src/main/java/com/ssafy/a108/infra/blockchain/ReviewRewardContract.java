package com.ssafy.a108.infra.blockchain;

import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.web3j.abi.FunctionEncoder;
import org.web3j.abi.datatypes.Function;
import org.web3j.abi.datatypes.generated.Uint16;
import org.web3j.abi.datatypes.generated.Uint256;
import org.web3j.crypto.Credentials;
import org.web3j.crypto.WalletUtils;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.core.methods.response.EthSendTransaction;
import org.web3j.tx.RawTransactionManager;

import java.math.BigInteger;
import java.time.LocalDateTime;
import java.time.ZoneOffset;
import java.util.Arrays;
import java.util.Collections;

@Slf4j
@Component
public class ReviewRewardContract {

    private final Web3j web3j;
    private final Credentials credentials;
    private final String contractAddress;
    private final String functionName;
    private final BigInteger gasPrice;
    private final BigInteger gasLimit;
    private final long chainId;

    public ReviewRewardContract(
            Web3j web3j,
            Credentials credentials,
            @Value("${web3.contract.review-ledger-address}") String contractAddress,
            @Value("${web3.contract.review-ledger-function:recordReviewContract}") String functionName,
            @Value("${web3.chain-id:11155111}") long chainId,
            @Value("${web3.gas-price:20000000000}") BigInteger gasPrice,
            @Value("${web3.gas-limit:300000}") BigInteger gasLimit) {
        this.web3j = web3j;
        this.credentials = credentials;
        this.contractAddress = contractAddress;
        this.functionName = functionName;
        this.chainId = chainId;
        this.gasPrice = gasPrice;
        this.gasLimit = gasLimit;
    }

    public String recordReviewContract(Integer reviewId, Integer orderId, Integer customerId,
                                       Integer storeId, Integer rewardPool, Short likeQuota,
                                       LocalDateTime expiredAt) {
        try {
            log.info("Signer address = {}", credentials.getAddress());
            log.info("Contract address = {} (len={})", contractAddress, contractAddress == null ? 0 : contractAddress.length());
            log.info("ChainId={}, GasPrice={}, GasLimit={}, Function={}", chainId, gasPrice, gasLimit, functionName);
            if (contractAddress == null || !WalletUtils.isValidAddress(contractAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid contract address: " + contractAddress);
            }
            BigInteger expiredEpoch = BigInteger.valueOf(expiredAt.toEpochSecond(ZoneOffset.UTC));
            Function function = new Function(
                    functionName,
                    Arrays.asList(
                            new Uint256(reviewId),
                            new Uint256(orderId),
                            new Uint256(customerId),
                            new Uint256(storeId),
                            new Uint256(rewardPool),
                            new Uint16(likeQuota),
                            new Uint256(expiredEpoch)
                    ),
                    Collections.emptyList()
            );
            String data = FunctionEncoder.encode(function);
            RawTransactionManager txManager = new RawTransactionManager(web3j, credentials, chainId);
            EthSendTransaction tx = txManager.sendTransaction(gasPrice, gasLimit, contractAddress, data, BigInteger.ZERO);
            if (tx.hasError()) {
                String errorMessage = tx.getError().getMessage();
                log.warn("Blockchain tx error: {}", errorMessage);
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, errorMessage);
            }
            return tx.getTransactionHash();
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Blockchain record failed", e);
            throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                    "블록체인 기록 중 오류가 발생했습니다: " + e.getMessage());
        }
    }

    public String getContractAddress() {
        return contractAddress;
    }
}
