package com.ssafy.a108.domain.account.entity;

import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "dummy_accounts")
public class DummyAccount {

    @Id
    @Column(name = "account_no", length = 16)
    private String accountNo;

    @Column(name = "user_key", nullable = false, length = 40)
    private String userKey;

    @Column(name = "user_id", nullable = false, length = 50)
    private String userId;
}