package com.ssafy.a108.domain.wallet.repository;

import com.ssafy.a108.domain.wallet.entity.Wallet;
import com.ssafy.a108.domain.wallet.entity.WalletType;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface WalletRepository extends JpaRepository<Wallet, Integer> {
    Optional<Wallet> findByUsers_UserId(Integer userId);
    Optional<Wallet> findByUsers_UserIdAndWalletType(Integer userId, WalletType walletType);
}
