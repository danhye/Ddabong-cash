package com.ssafy.a108.domain.blockchain.repository;

import com.ssafy.a108.domain.blockchain.entity.BlockchainTransaction;
import com.ssafy.a108.domain.blockchain.entity.BlockchainTxType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface BlockchainTransactionRepository extends JpaRepository<BlockchainTransaction, Integer> {
    Optional<BlockchainTransaction> findByTxTypeAndReferenceId(BlockchainTxType txType, Integer referenceId);
}
