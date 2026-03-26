package com.ssafy.a108.global.error;

import lombok.Getter;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;

@Getter
@RequiredArgsConstructor
public enum ErrorCode {

    // Common
    INVALID_REQUEST(HttpStatus.BAD_REQUEST, "INVALID_REQUEST", "Invalid request."),
    UNAUTHORIZED(HttpStatus.UNAUTHORIZED, "UNAUTHORIZED", "Unauthorized."),
    FORBIDDEN(HttpStatus.FORBIDDEN, "FORBIDDEN", "Forbidden."),
    NOT_FOUND(HttpStatus.NOT_FOUND, "NOT_FOUND", "Not found."),
    INTERNAL_SERVER_ERROR(HttpStatus.INTERNAL_SERVER_ERROR, "INTERNAL_SERVER_ERROR", "Internal server error."),

    // User / Auth
    DUPLICATE_EMAIL(HttpStatus.CONFLICT, "DUPLICATE_EMAIL", "Email already exists."),
    DUPLICATE_BUSINESS_NUMBER(HttpStatus.CONFLICT, "DUPLICATE_BUSINESS_NUMBER", "Business number already exists."),
    INVALID_CREDENTIALS(HttpStatus.UNAUTHORIZED, "INVALID_CREDENTIALS", "Invalid credentials."),
    INACTIVE_ACCOUNT(HttpStatus.FORBIDDEN, "INACTIVE_ACCOUNT", "Inactive account."),
    ALREADY_INACTIVE(HttpStatus.CONFLICT, "ALREADY_INACTIVE", "Account already inactive."),
    USER_NOT_FOUND(HttpStatus.NOT_FOUND, "USER_NOT_FOUND", "User not found."),
    INVALID_TOKEN(HttpStatus.UNAUTHORIZED, "INVALID_TOKEN", "Invalid token."),
    EXPIRED_TOKEN(HttpStatus.UNAUTHORIZED, "EXPIRED_TOKEN", "Token expired."),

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
    CONTRACT_NOT_FOUND(HttpStatus.NOT_FOUND, "CONTRACT_NOT_FOUND", "Contract not found."),
    CONTRACT_ALREADY_EXISTS(HttpStatus.CONFLICT, "CONTRACT_ALREADY_EXISTS", "Contract already exists."),
    NOT_AGREED(HttpStatus.BAD_REQUEST, "NOT_AGREED", "Not agreed."),
    BLOCKCHAIN_RECORD_NOT_FOUND(HttpStatus.NOT_FOUND, "BLOCKCHAIN_RECORD_NOT_FOUND", "Blockchain record not found."),

    // Review
    REVIEW_NOT_FOUND(HttpStatus.NOT_FOUND, "REVIEW_NOT_FOUND", "Review not found."),
    REVIEW_ALREADY_EXISTS(HttpStatus.CONFLICT, "REVIEW_ALREADY_EXISTS", "Review already exists."),
    REVIEW_PERIOD_EXPIRED(HttpStatus.CONFLICT, "REVIEW_PERIOD_EXPIRED", "Review period expired."),
    SELF_LIKE_NOT_ALLOWED(HttpStatus.BAD_REQUEST, "SELF_LIKE_NOT_ALLOWED", "Self-like not allowed."),
    DUPLICATE_LIKE(HttpStatus.CONFLICT, "DUPLICATE_LIKE", "Duplicate like."),
    LIKE_QUOTA_EXCEEDED(HttpStatus.BAD_REQUEST, "LIKE_QUOTA_EXCEEDED", "Like quota exceeded."),
    LIKE_PERIOD_EXPIRED(HttpStatus.BAD_REQUEST, "LIKE_PERIOD_EXPIRED", "Like period expired."),
    DIFFERENT_STORE(HttpStatus.BAD_REQUEST, "DIFFERENT_STORE", "Different store."),
    INVALID_RATING(HttpStatus.BAD_REQUEST, "INVALID_RATING", "Invalid rating."),

    // Reward
    WALLET_NOT_FOUND(HttpStatus.NOT_FOUND, "WALLET_NOT_FOUND", "Wallet not found."),
    INSUFFICIENT_BALANCE(HttpStatus.BAD_REQUEST, "INSUFFICIENT_BALANCE", "Insufficient balance."),
    INVALID_AMOUNT(HttpStatus.BAD_REQUEST, "INVALID_AMOUNT", "Invalid amount."),
    TRANSFER_FAILED(HttpStatus.BAD_GATEWAY, "TRANSFER_FAILED", "Transfer failed."),
    INVALID_WALLET_ADDRESS(HttpStatus.BAD_REQUEST, "INVALID_WALLET_ADDRESS", "Invalid wallet address."),
    INVALID_TX_TYPE(HttpStatus.BAD_REQUEST, "INVALID_TX_TYPE", "Invalid transaction type."),
    INVALID_TX_DIRECTION(HttpStatus.BAD_REQUEST, "INVALID_TX_DIRECTION", "Invalid transaction direction."),
    INVALID_REWARD_TYPE(HttpStatus.BAD_REQUEST, "INVALID_REWARD_TYPE", "Invalid reward type."),

    // Idempotency
    DUPLICATE_REQUEST(HttpStatus.CONFLICT, "DUPLICATE_REQUEST", "Duplicate request."),

    // AI
    NO_REVIEWS(HttpStatus.BAD_REQUEST, "NO_REVIEWS", "No reviews."),
    ANALYSIS_IN_PROGRESS(HttpStatus.CONFLICT, "ANALYSIS_IN_PROGRESS", "Analysis in progress."),
    REPORT_NOT_FOUND(HttpStatus.NOT_FOUND, "REPORT_NOT_FOUND", "Report not found."),
    ANALYSIS_NOT_FOUND(HttpStatus.NOT_FOUND, "ANALYSIS_NOT_FOUND", "Analysis not found.");

    private final HttpStatus httpStatus;
    private final String code;
    private final String message;
}
