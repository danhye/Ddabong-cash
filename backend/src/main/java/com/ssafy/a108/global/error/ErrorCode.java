package com.ssafy.a108.global.error;

import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;

@Getter
@RequiredArgsConstructor
public enum ErrorCode {

    // Common
    INVALID_REQUEST(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", "잘못된 요청입니다."),
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "인증이 필요합니다."),
    FORBIDDEN(HttpStatus.FORBIDDEN, "FORBIDDEN", "접근 권한이 없습니다."),
    NOT_FOUND(HttpStatus.NOT_FOUND, "NOT_FOUND", "존재하지 않는 리소스입니다."),
    INTERNAL_SERVER_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "INTERNAL_SERVER_ERROR", "서버 내부 오류가 발생했습니다."),

    // User / Auth
    DUPLICATE_EMAIL(HttpStatus.CONFLICT, "DUPLICATE_EMAIL", "이미 사용 중인 이메일입니다."),
    DUPLICATE_BUSINESS_NUMBER(HttpStatus.CONFLICT, "DUPLICATE_BUSINESS_NUMBER", "이미 등록된 사업자 번호입니다."),
    INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "이메일 또는 비밀번호가 올바르지 않습니다."),
    INACTIVE_ACCOUNT(HttpStatus.FORBIDDEN, "INACTIVE_ACCOUNT", "비활성화된 계정입니다."),
    ALREADY_INACTIVE(HttpStatus.CONFLICT, "ALREADY_INACTIVE", "이미 비활성화된 계정입니다."),
    USER_NOT_FOUND(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "존재하지 않는 사용자입니다."),
    INVALID_TOKEN(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", "유효하지 않은 토큰입니다."),
    EXPIRED_TOKEN(HttpStatus.UNAUTHORIZED, "EXPIRED_TOKEN", "만료된 토큰입니다."),


    // Account
    DUPLICATE_ACCOUNT(HttpStatus.CONFLICT, "DUPLICATE_ACCOUNT", "Account already exists."),
    ACCOUNT_NOT_FOUND(HttpStatus.NOT_FOUND, "ACCOUNT_NOT_FOUND", "Account not found."),
    INVALID_BANK_CODE(HttpStatus.BAD_REQUEST, "INVALID_BANK_CODE", "Invalid bank code."),
    INVALID_ACCOUNT_NO(HttpStatus.BAD_REQUEST, "INVALID_ACCOUNT_NO", "Invalid account number."),
    INVALID_AUTH_CODE(HttpStatus.BAD_REQUEST, "INVALID_AUTH_CODE", "Invalid auth code."),

    // Store
    STORE_NOT_FOUND(HttpStatus.NOT_FOUND, "STORE_NOT_FOUND", "Store not found."),
    STORE_INACTIVE(HttpStatus.NOT_FOUND, "STORE_INACTIVE", "Store inactive."),

    //Menu
    MENU_NOT_FOUND(HttpStatus.NOT_FOUND, "MENU_NOT_FOUND", "존재하지 않는 메뉴입니다."),
    MENU_NOT_AVAILABLE(HttpStatus.CONFLICT, "MENU_NOT_AVAILABLE", "판매 중이 아닌 메뉴가 포함되어 있습니다."),

    // Order
    ORDER_NOT_FOUND(HttpStatus.NOT_FOUND, "ORDER_NOT_FOUND", "존재하지 않는 주문입니다."),
    INVALID_STATUS_TRANSITION(HttpStatus.BAD_REQUEST, "INVALID_STATUS_TRANSITION", "유효하지 않은 주문 상태 전환입니다."),
    ALREADY_AGREED(HttpStatus.BAD_REQUEST, "ALREADY_AGREED", "이미 리뷰 이벤트에 동의한 주문입니다."),
    ORDER_NOT_DELIVERED(HttpStatus.CONFLICT, "ORDER_NOT_DELIVERED", "배달 완료 전 주문입니다."),
    SETTLEMENT_NOT_FOUND(HttpStatus.NOT_FOUND, "SETTLEMENT_NOT_FOUND", "아직 정산이 완료되지 않은 주문입니다."),

    // Contract
    CONTRACT_NOT_FOUND(HttpStatus.NOT_FOUND, "CONTRACT_NOT_FOUND", "리뷰 계약을 찾을 수 없습니다."),
    CONTRACT_ALREADY_EXISTS(HttpStatus.CONFLICT, "CONTRACT_ALREADY_EXISTS", "이미 존재하는 리뷰 계약입니다."),
    NOT_AGREED(HttpStatus.BAD_REQUEST, "NOT_AGREED", "리뷰 이벤트에 동의하지 않은 주문입니다."),
    BLOCKCHAIN_RECORD_NOT_FOUND(HttpStatus.NOT_FOUND, "BLOCKCHAIN_RECORD_NOT_FOUND", "블록체인 기록을 찾을 수 없습니다."),

    // Review
    REVIEW_NOT_FOUND(HttpStatus.NOT_FOUND, "REVIEW_NOT_FOUND", "존재하지 않는 리뷰입니다."),
    REVIEW_ALREADY_EXISTS(HttpStatus.CONFLICT, "REVIEW_ALREADY_EXISTS", "이미 작성된 리뷰가 있습니다."),
    REVIEW_PERIOD_EXPIRED(HttpStatus.CONFLICT, "REVIEW_PERIOD_EXPIRED", "리뷰 작성 기간이 만료되었습니다."),
    SELF_LIKE_NOT_ALLOWED(HttpStatus.BAD_REQUEST, "SELF_LIKE_NOT_ALLOWED", "본인 리뷰에는 좋아요를 할 수 없습니다."),
    DUPLICATE_LIKE(HttpStatus.CONFLICT, "DUPLICATE_LIKE", "이미 좋아요한 리뷰입니다."),
    LIKE_QUOTA_EXCEEDED(HttpStatus.BAD_REQUEST, "LIKE_QUOTA_EXCEEDED", "좋아요 횟수를 초과했습니다."),
    LIKE_PERIOD_EXPIRED(HttpStatus.BAD_REQUEST, "LIKE_PERIOD_EXPIRED", "좋아요 가능 기간이 만료되었습니다."),
    DIFFERENT_STORE(HttpStatus.BAD_REQUEST, "DIFFERENT_STORE", "다른 가게의 리뷰에는 좋아요를 할 수 없습니다."),
    INVALID_RATING(HttpStatus.BAD_REQUEST, "INVALID_RATING", "유효하지 않은 평점입니다."),

    // Reward
    WALLET_NOT_FOUND(HttpStatus.NOT_FOUND, "WALLET_NOT_FOUND", "지갑을 찾을 수 없습니다."),
    INSUFFICIENT_BALANCE(HttpStatus.BAD_REQUEST, "INSUFFICIENT_BALANCE", "잔액이 부족합니다."),
    INVALID_AMOUNT(HttpStatus.BAD_REQUEST, "INVALID_AMOUNT", "유효하지 않은 금액입니다."),
    TRANSFER_FAILED(HttpStatus.BAD_GATEWAY, "TRANSFER_FAILED", "이체에 실패했습니다."),
    INVALID_WALLET_ADDRESS(HttpStatus.BAD_REQUEST, "INVALID_WALLET_ADDRESS", "유효하지 않은 지갑 주소입니다."),
    INVALID_TX_TYPE(HttpStatus.BAD_REQUEST, "INVALID_TX_TYPE", "유효하지 않은 트랜잭션 타입입니다."),
    INVALID_TX_DIRECTION(HttpStatus.BAD_REQUEST, "INVALID_TX_DIRECTION", "유효하지 않은 트랜잭션 방향입니다."),
    INVALID_REWARD_TYPE(HttpStatus.BAD_REQUEST, "INVALID_REWARD_TYPE", "유효하지 않은 보상 타입입니다."),

    // Idempotency
    DUPLICATE_REQUEST(HttpStatus.CONFLICT, "DUPLICATE_REQUEST", "Duplicate request."),

    // AI
    NO_REVIEWS(HttpStatus.BAD_REQUEST, "NO_REVIEWS", "분석할 리뷰가 부족합니다."),
    ANALYSIS_IN_PROGRESS(HttpStatus.CONFLICT, "ANALYSIS_IN_PROGRESS", "분석이 진행 중입니다."),
    REPORT_NOT_FOUND(HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND", "분석할 리뷰가 부족합니다."),
    ANALYSIS_NOT_FOUND(HttpStatus.NOT_FOUND, "ANALYSIS_NOT_FOUND", "분석 결과를 찾을 수 없습니다.");

    private final HttpStatus httpStatus;
    private final String code;
    private final String message;
}
