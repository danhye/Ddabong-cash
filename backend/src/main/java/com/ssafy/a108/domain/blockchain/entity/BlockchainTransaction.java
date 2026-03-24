package com.ssafy.a108.domain.blockchain.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "blockchain_transactions")
public class BlockchainTransaction {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "blockchain_transaction_id")
    private Integer blockchainTransactionId;

    @Column(name = "tx_hash", nullable = false, unique = true, length = 66)
    private String txHash;

    @Column(name = "contract_address", nullable = false, length = 42)
    private String contractAddress;

    @Column(name = "tx_type", nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private BlockchainTxType txType;

    @Column(name = "reference_id", nullable = false)
    private Integer referenceId;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public BlockchainTransaction(String txHash, String contractAddress,
                                 BlockchainTxType txType, Integer referenceId) {
        this.txHash = txHash;
        this.contractAddress = contractAddress;
        this.txType = txType;
        this.referenceId = referenceId;
        this.createdAt = LocalDateTime.now();
    }
}