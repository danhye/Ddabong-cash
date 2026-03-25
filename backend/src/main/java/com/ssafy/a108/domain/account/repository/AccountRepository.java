package com.ssafy.a108.domain.account.repository;

import com.ssafy.a108.domain.account.entity.Account;
import org.springframework.data.jpa.repository.JpaRepository;

import java.util.Optional;

public interface AccountRepository extends JpaRepository<Account, Integer> {

    Optional<Account> findByUser_UserId(Integer userId);

    boolean existsByUser_UserId(Integer userId);
}