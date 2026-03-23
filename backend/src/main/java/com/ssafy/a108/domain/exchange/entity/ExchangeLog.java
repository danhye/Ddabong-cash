package com.ssafy.a108.domain.exchange.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "exchange_logs")
public class ExchangeLog {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "exchange_log_id")
    private Integer exchangeLogId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "exchange_id", nullable = false)
    private Exchange exchange;

    @Column(name = "log_type", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private ExchangeLogType logType;

    @Column(name = "log_message", nullable = false, length = 255)
    private String logMessage;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public ExchangeLog(Exchange exchange, ExchangeLogType logType, String logMessage) {
        this.exchange = exchange;
        this.logType = logType;
        this.logMessage = logMessage;
        this.createdAt = LocalDateTime.now();
    }
}