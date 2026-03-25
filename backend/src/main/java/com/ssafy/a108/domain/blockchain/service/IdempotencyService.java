package com.ssafy.a108.domain.blockchain.service;

import com.ssafy.a108.domain.blockchain.entity.IdempotencyRequestType;
import com.ssafy.a108.domain.blockchain.repository.IdempotencyKeyRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import com.ssafy.a108.infra.redis.RedisService;
import org.springframework.stereotype.Service;

import java.time.Duration;

@Service
public class IdempotencyService {

    private static final Duration IDEMPOTENCY_TTL = Duration.ofMinutes(10);
    private static final String IDEMPOTENCY_PREFIX = "idempotency:";

    private final RedisService redisService;
    private final IdempotencyKeyRepository idempotencyKeyRepository;

    public IdempotencyService(RedisService redisService, IdempotencyKeyRepository idempotencyKeyRepository) {
        this.redisService = redisService;
        this.idempotencyKeyRepository = idempotencyKeyRepository;
    }

    public void validateAndReserve(String idempotencyKey, IdempotencyRequestType requestType) {
        if (idempotencyKey == null || idempotencyKey.isBlank()) {
            throw new BusinessException(ErrorCode.INVALID_REQUEST);
        }
        if (idempotencyKeyRepository.existsByIdempotencyKeyAndRequestType(idempotencyKey, requestType)) {
            throw new BusinessException(ErrorCode.DUPLICATE_REQUEST);
        }
        boolean reserved = redisService.setIfAbsent(buildRedisKey(idempotencyKey, requestType),
                "1", IDEMPOTENCY_TTL);
        if (!reserved) {
            throw new BusinessException(ErrorCode.DUPLICATE_REQUEST);
        }
    }

    public void releaseReservation(String idempotencyKey, IdempotencyRequestType requestType) {
        redisService.delete(buildRedisKey(idempotencyKey, requestType));
    }

    private String buildRedisKey(String idempotencyKey, IdempotencyRequestType requestType) {
        return IDEMPOTENCY_PREFIX + requestType + ":" + idempotencyKey;
    }
}
