package com.ssafy.a108.domain.account.entity;

import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Getter
@Setter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "accounts")
public class Account extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "account_id")
    private Integer accountId;

    @Column(name = "bank_code", nullable = false, length = 3)
    private String bankCode;

    // 암호화된 계좌번호 저장
    @Column(name = "account_number", nullable = false, length = 255)
    private String accountNumber;

    // 암호화된 예금주명 저장
    @Column(name = "account_holder_name", nullable = false, length = 255)
    private String accountHolderName;

    // users 테이블과 N:1 단방향
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id", nullable = false)
    private User user;

    @Builder
    public Account(String bankCode, String accountNumber,
                   String accountHolderName, User user) {
        this.bankCode = bankCode;
        this.accountNumber = accountNumber;
        this.accountHolderName = accountHolderName;
        this.user = user;
    }
}