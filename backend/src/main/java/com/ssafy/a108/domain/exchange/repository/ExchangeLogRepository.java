package com.ssafy.a108.domain.exchange.repository;

import com.ssafy.a108.domain.exchange.entity.ExchangeLog;
import org.springframework.data.jpa.repository.JpaRepository;

public interface ExchangeLogRepository extends JpaRepository<ExchangeLog, Integer> {
}
