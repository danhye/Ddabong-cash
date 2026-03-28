package com.ssafy.a108.domain.business.entity;

import com.ssafy.a108.domain.user.entity.User;
import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "business")
public class Business extends BaseEntity {

    @Id
    @Column(name = "business_id")
    private Integer businessId;

    @MapsId
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "business_id")
    private User user;

    @Column(name = "business_number", nullable = false, length = 12)
    private String businessNumber;

    @Column(name = "owner_name", nullable = false, length = 100)
    private String ownerName;

    @Column(name = "bank_code", length = 3)
    private String bankCode;

    @Column(name = "account_no", length = 20)
    private String accountNo;

    @Builder
    public Business(User user, String businessNumber, String ownerName, String bankCode, String accountNo) {
        this.user = user;
        this.businessNumber = businessNumber;
        this.ownerName = ownerName;
        this.bankCode = bankCode;
        this.accountNo = accountNo;
    }

    public void updateOwnerName(String ownerName) {
        if (ownerName != null && !ownerName.isBlank()) {
            this.ownerName = ownerName;
        }
    }

    public void updateAccount(String bankCode, String accountNo) {
        if (bankCode != null && !bankCode.isBlank()) {
            this.bankCode = bankCode;
        }
        if (accountNo != null && !accountNo.isBlank()) {
            this.accountNo = accountNo;
        }
    }
}