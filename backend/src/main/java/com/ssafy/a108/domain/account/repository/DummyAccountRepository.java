package com.ssafy.a108.domain.account.repository;

import com.ssafy.a108.domain.account.entity.DummyAccount;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface DummyAccountRepository
        extends JpaRepository<DummyAccount, String> {

    Optional<DummyAccount> findByAccountNo(String accountNo);
}