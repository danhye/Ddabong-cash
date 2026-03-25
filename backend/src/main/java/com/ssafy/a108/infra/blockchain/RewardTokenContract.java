package com.ssafy.a108.infra.blockchain;

import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.extern.slf4j.Slf4j;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import org.web3j.abi.FunctionEncoder;
import org.web3j.abi.FunctionReturnDecoder;
import org.web3j.abi.datatypes.Address;
import org.web3j.abi.datatypes.Function;
import org.web3j.abi.datatypes.Type;
import org.web3j.abi.datatypes.generated.Uint8;
import org.web3j.abi.datatypes.generated.Uint256;
import org.web3j.crypto.Credentials;
import org.web3j.crypto.WalletUtils;
import org.web3j.protocol.Web3j;
import org.web3j.protocol.core.DefaultBlockParameterName;
import org.web3j.protocol.core.methods.request.Transaction;
import org.web3j.protocol.core.methods.response.EthCall;
import org.web3j.protocol.core.methods.response.EthSendTransaction;
import org.web3j.tx.RawTransactionManager;

import java.math.BigInteger;
import java.util.Arrays;
import java.util.Collections;
import java.util.List;

@Slf4j
@Component
public class RewardTokenContract {

    private final Web3j web3j;
    private final Credentials credentials;
    private final String tokenAddress;
    private final String transferFunction;
    private final BigInteger gasPrice;
    private final BigInteger gasLimit;
    private final long chainId;
    private volatile Integer cachedDecimals;

    public RewardTokenContract(
            Web3j web3j,
            Credentials credentials,
            @Value("${web3.contract.reward-token-address}") String tokenAddress,
            @Value("${web3.contract.reward-token-function:transfer}") String transferFunction,
            @Value("${web3.chain-id:11155111}") long chainId,
            @Value("${web3.gas-price:20000000000}") BigInteger gasPrice,
            @Value("${web3.gas-limit:300000}") BigInteger gasLimit) {
        this.web3j = web3j;
        this.credentials = credentials;
        this.tokenAddress = tokenAddress;
        this.transferFunction = transferFunction;
        this.chainId = chainId;
        this.gasPrice = gasPrice;
        this.gasLimit = gasLimit;
    }

    public String transfer(String toAddress, Integer amount) {
        try {
            if (tokenAddress == null || !WalletUtils.isValidAddress(tokenAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid reward token address: " + tokenAddress);
            }
            if (toAddress == null || !WalletUtils.isValidAddress(toAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid recipient address: " + toAddress);
            }
            int decimals = getTokenDecimals();
            BigInteger scaledAmount = BigInteger.valueOf(amount)
                    .multiply(BigInteger.TEN.pow(decimals));

            Function function = new Function(
                    transferFunction,
                    Arrays.asList(
                            new Address(toAddress),
                            new Uint256(scaledAmount)
                    ),
                    Collections.emptyList()
            );
            String data = FunctionEncoder.encode(function);
            RawTransactionManager txManager = new RawTransactionManager(web3j, credentials, chainId);
            EthSendTransaction tx = txManager.sendTransaction(gasPrice, gasLimit, tokenAddress, data, BigInteger.ZERO);
            if (tx.hasError()) {
                String errorMessage = tx.getError().getMessage();
                log.warn("Reward token tx error: {}", errorMessage);
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, errorMessage);
            }
            return tx.getTransactionHash();
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Reward token transfer failed", e);
            throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                    "블록체인 기록 중 오류가 발생했습니다: " + e.getMessage());
        }
    }

    public String transferWithPrivateKey(String toAddress, Integer amount, String privateKeyHex) {
        try {
            if (tokenAddress == null || !WalletUtils.isValidAddress(tokenAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid reward token address: " + tokenAddress);
            }
            if (toAddress == null || !WalletUtils.isValidAddress(toAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid recipient address: " + toAddress);
            }
            if (privateKeyHex == null || privateKeyHex.isBlank()) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid private key");
            }
            String normalizedKey = privateKeyHex.startsWith("0x") ? privateKeyHex : "0x" + privateKeyHex;
            Credentials userCredentials = Credentials.create(normalizedKey);

            int decimals = getTokenDecimals();
            BigInteger scaledAmount = BigInteger.valueOf(amount)
                    .multiply(BigInteger.TEN.pow(decimals));

            Function function = new Function(
                    transferFunction,
                    Arrays.asList(
                            new Address(toAddress),
                            new Uint256(scaledAmount)
                    ),
                    Collections.emptyList()
            );
            String data = FunctionEncoder.encode(function);
            RawTransactionManager txManager = new RawTransactionManager(web3j, userCredentials, chainId);
            EthSendTransaction tx = txManager.sendTransaction(gasPrice, gasLimit, tokenAddress, data, BigInteger.ZERO);
            if (tx.hasError()) {
                String errorMessage = tx.getError().getMessage();
                log.warn("Reward token tx error: {}", errorMessage);
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, errorMessage);
            }
            return tx.getTransactionHash();
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            log.error("Reward token transfer failed", e);
            throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                    "블록체인 기록 중 오류가 발생했습니다: " + e.getMessage());
        }
    }

    public String getTokenAddress() {
        return tokenAddress;
    }

    public int getTokenDecimals() {
        if (cachedDecimals != null) {
            return cachedDecimals;
        }
        try {
            Function function = new Function(
                    "decimals",
                    Collections.emptyList(),
                    List.of(new org.web3j.abi.TypeReference<Uint8>() {})
            );
            String data = FunctionEncoder.encode(function);
            EthCall response = web3j.ethCall(
                    Transaction.createEthCallTransaction(credentials.getAddress(), tokenAddress, data),
                    DefaultBlockParameterName.LATEST
            ).send();
            if (response.hasError()) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, response.getError().getMessage());
            }
            List<Type> decoded = FunctionReturnDecoder.decode(response.getValue(), function.getOutputParameters());
            if (decoded.isEmpty()) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, "Failed to decode token decimals");
            }
            int decimals = ((Uint8) decoded.get(0)).getValue().intValue();
            cachedDecimals = decimals;
            return decimals;
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                    "Failed to fetch token decimals: " + e.getMessage());
        }
    }

    public BigInteger balanceOf(String walletAddress) {
        try {
            if (tokenAddress == null || !WalletUtils.isValidAddress(tokenAddress)) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                        "Invalid reward token address: " + tokenAddress);
            }
            if (walletAddress == null || !WalletUtils.isValidAddress(walletAddress)) {
                throw new BusinessException(ErrorCode.INVALID_WALLET_ADDRESS);
            }

            Function function = new Function(
                    "balanceOf",
                    List.of(new Address(walletAddress)),
                    List.of(new org.web3j.abi.TypeReference<Uint256>() {})
            );
            String data = FunctionEncoder.encode(function);
            EthCall response = web3j.ethCall(
                    Transaction.createEthCallTransaction(credentials.getAddress(), tokenAddress, data),
                    DefaultBlockParameterName.LATEST
            ).send();
            if (response.hasError()) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, response.getError().getMessage());
            }
            List<Type> decoded = FunctionReturnDecoder.decode(response.getValue(), function.getOutputParameters());
            if (decoded.isEmpty()) {
                throw new BusinessException(ErrorCode.TRANSFER_FAILED, "Failed to decode balanceOf");
            }
            return ((Uint256) decoded.get(0)).getValue();
        } catch (BusinessException e) {
            throw e;
        } catch (Exception e) {
            throw new BusinessException(ErrorCode.TRANSFER_FAILED,
                    "Failed to fetch onchain balance: " + e.getMessage());
        }
    }
}
