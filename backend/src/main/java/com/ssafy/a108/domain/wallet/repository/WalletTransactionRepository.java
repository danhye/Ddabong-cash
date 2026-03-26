package com.ssafy.a108.domain.wallet.repository;

import com.ssafy.a108.domain.wallet.dto.WalletTransactionResponse;
import com.ssafy.a108.domain.wallet.entity.TxDirection;
import com.ssafy.a108.domain.wallet.entity.WalletTransaction;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface WalletTransactionRepository extends JpaRepository<WalletTransaction, Integer> {

    @Query("""
            select new com.ssafy.a108.domain.wallet.dto.WalletTransactionResponse(
                wt.walletTransactionId,
                wt.walletTxType,
                wt.txDirection,
                wt.txAmount,
                wt.referenceId,
                wt.createdAt
            )
            from WalletTransaction wt
            where wt.wallet.walletId = :walletId
              and (:txType is null or wt.walletTxType = :txType)
              and (:txDirection is null or wt.txDirection = :txDirection)
            """)
    Page<WalletTransactionResponse> findWalletTransactions(@Param("walletId") Integer walletId,
                                                           @Param("txType") WalletTxType txType,
                                                           @Param("txDirection") TxDirection txDirection,
                                                           Pageable pageable);
}
