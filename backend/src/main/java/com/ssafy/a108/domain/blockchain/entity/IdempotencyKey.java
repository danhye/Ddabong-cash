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
@Table(name = "idempotency_keys")
public class IdempotencyKey {

    @Id
    @Column(name = "idempotency_key", length = 100)
    private String idempotencyKey;

    @Column(name = "request_type", nullable = false, length = 30)
    @Enumerated(EnumType.STRING)
    private IdempotencyRequestType requestType;

    @Column(name = "reference_id", nullable = false)
    private Integer referenceId;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public IdempotencyKey(String idempotencyKey, IdempotencyRequestType requestType,
                          Integer referenceId) {
        this.idempotencyKey = idempotencyKey;
        this.requestType = requestType;
        this.referenceId = referenceId;
        this.createdAt = LocalDateTime.now();
    }
}