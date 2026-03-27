package com.ssafy.a108.domain.wallet.repository;

import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletTxType;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface WalletRepository extends JpaRepository<Wallet, Integer> {
    Optional<Wallet> findByUser_UserId(Integer userId);
    Optional<Wallet> findByUser_UserIdAndWalletType(Integer userId, WalletType walletType);
    Optional<Wallet> findByWalletType(WalletTxType walletTxType);
}
