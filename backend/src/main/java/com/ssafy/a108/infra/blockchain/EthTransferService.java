package com.ssafy.a108.infra.blockchain;

import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.web3j.crypto.Credentials;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.core.methods.response.EthSendTransaction;
import org.web3j.tx.RawTransactionManager;

import java.math.BigInteger;

@Slf4j
@Service
public class EthTransferService {

    private final Web3j web3j;
    private final Credentials credentials;
    private final long chainId;
    private final BigInteger gasPrice;

    // Gas비용
    private static final BigInteger GAS_FEE_AMOUNT =
            new BigInteger("5000000000000000"); // 0.005 ETH
    // ETH 전송 기본 Gas
    private static final BigInteger ETH_TRANSFER_GAS =
            BigInteger.valueOf(21000);

    public EthTransferService(
            Web3j web3j,
            Credentials credentials,
            @Value("${web3.chain-id:11155111}") long chainId,
            @Value("${web3.gas-price:20000000000}") BigInteger gasPrice) {
        this.web3j = web3j;
        this.credentials = credentials;
        this.chainId = chainId;
        this.gasPrice = gasPrice;
    }

    // 소비자 지갑에 소량 ETH 전송 (Gas비용)
    public void sendGasFee(String toAddress) {
        try {
            RawTransactionManager txManager =
                    new RawTransactionManager(web3j, credentials, chainId);

            EthSendTransaction tx = txManager.sendTransaction(
                    gasPrice,
                    ETH_TRANSFER_GAS,
                    toAddress,
                    "",
                    GAS_FEE_AMOUNT
            );

            if (tx.hasError()) {
                log.error("Gas비 전송 실패 - to: {}, error: {}",
                        toAddress, tx.getError().getMessage());
            } else {
                log.info("Gas비 전송 완료 - to: {}, txHash: {}",
                        toAddress, tx.getTransactionHash());
            }
        } catch (Exception e) {
            log.error("Gas비 전송 실패 - to: {}", toAddress, e);
        }
    }
}