package com.ssafy.a108.domain.exchange.repository;

import com.ssafy.a108.domain.exchange.entity.Exchange;
import com.ssafy.a108.domain.exchange.entity.ExchangeStatus;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;

public interface ExchangeRepository extends JpaRepository<Exchange, Integer> {
    Page<Exchange> findByWallet_WalletId(Integer walletId, Pageable pageable);

    Page<Exchange> findByWallet_WalletIdAndExchangeStatus(Integer walletId, ExchangeStatus status, Pageable pageable);
}
