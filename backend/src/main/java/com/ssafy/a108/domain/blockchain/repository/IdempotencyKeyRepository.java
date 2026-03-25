package com.ssafy.a108.domain.blockchain.repository;

import com.ssafy.a108.domain.blockchain.entity.IdempotencyKey;
import com.ssafy.a108.domain.blockchain.entity.IdempotencyRequestType;
import org.springframework.data.jpa.repository.JpaRepository;

public interface IdempotencyKeyRepository extends JpaRepository<IdempotencyKey, String> {
    boolean existsByIdempotencyKeyAndRequestType(String idempotencyKey, IdempotencyRequestType requestType);
}
