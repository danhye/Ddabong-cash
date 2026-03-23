package com.ssafy.a108.domain.business.entity;

import com.ssafy.a108.domain.user.entity.Users;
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
    private Users users;

    @Column(name = "business_number", nullable = false, length = 12)
    private String businessNumber;

    @Column(name = "owner_name", nullable = false, length = 100)
    private String ownerName;

    @Builder
    public Business(Users users, String businessNumber, String ownerName) {
        this.users = users;
        this.businessNumber = businessNumber;
        this.ownerName = ownerName;
    }

    public void updateOwnerName(String ownerName) {
        if (ownerName != null && !ownerName.isBlank()) {
            this.ownerName = ownerName;
        }
    }
}