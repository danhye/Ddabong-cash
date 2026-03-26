package com.ssafy.a108.domain.order.dto.response;

import lombok.Builder;
import lombok.Getter;
import java.time.LocalDateTime;

@Getter
@Builder
public class OrderWritableResponse {
    private Integer orderId;
    private Boolean writable;
    private String reason;
    private LocalDateTime deliveredAt;
    private LocalDateTime expiredAt;
    private Boolean reviewContractAgreed;
    private Boolean alreadyWritten;
}
