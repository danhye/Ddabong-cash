package com.ssafy.a108.domain.user.entity;

import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "customer")
public class Customer extends BaseEntity {

    @Id
    @Column(name = "customer_id")
    private Integer customerId;

    // users 테이블과 1:1 관계 (단방향)
    @MapsId
    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id")
    private Users users;

    @Column(name = "nickname", nullable = false, length = 50)
    private String nickname;

    @Column(name = "phone1", nullable = false, length = 3)
    private String phone1;

    @Column(name = "phone2", nullable = false, length = 4)
    private String phone2;

    @Column(name = "phone3", nullable = false, length = 4)
    private String phone3;

    @Column(name = "default_address", nullable = false, length = 255)
    private String defaultAddress;

    @Column(name = "detail_address", length = 255)
    private String detailAddress;

    @Builder
    public Customer(Users users, String nickname,
                    String phone1, String phone2, String phone3,
                    String defaultAddress, String detailAddress) {
        this.users = users;
        this.nickname = nickname;
        this.phone1 = phone1;
        this.phone2 = phone2;
        this.phone3 = phone3;
        this.defaultAddress = defaultAddress;
        this.detailAddress = detailAddress;
    }

    // 프로필 수정
    public void updateProfile(String nickname,
                              String phone1, String phone2, String phone3,
                              String defaultAddress, String detailAddress) {
        if (nickname != null && !nickname.isBlank()) {
            this.nickname = nickname;
        }
        if (phone1 != null && !phone1.isBlank()) {
            this.phone1 = phone1;
        }
        if (phone2 != null && !phone2.isBlank()) {
            this.phone2 = phone2;
        }
        if (phone3 != null && !phone3.isBlank()) {
            this.phone3 = phone3;
        }
        if (defaultAddress != null && !defaultAddress.isBlank()) {
            this.defaultAddress = defaultAddress;
        }
        if (detailAddress != null) {
            this.detailAddress = detailAddress;
        }
    }
}