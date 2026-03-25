package com.ssafy.a108.domain.wallet.entity;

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
@Table(name = "wallets")
public class Wallet extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "wallet_id")
    private Integer walletId;

    @Column(name = "wallet_type", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private WalletType walletType;

    @Column(name = "wallet_address", nullable = false, length = 42)
    private String walletAddress;

    @Column(name = "wallet_private_key_enc", length = 512)
    private String walletPrivateKeyEnc;

    @Column(name = "balance", nullable = false)
    private Integer balance;

    // users 테이블과 N:1 단방향
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private Users users;

    @Builder
    public Wallet(WalletType walletType, String walletAddress, String walletPrivateKeyEnc, Users users) {
        this.walletType = walletType;
        this.walletAddress = walletAddress;
        this.walletPrivateKeyEnc = walletPrivateKeyEnc;
        this.balance = 0;
        this.users = users;
    }

    // 잔액 증가
    public void increaseBalance(int amount) {
        this.balance += amount;
    }

    // 잔액 감소
    public void decreaseBalance(int amount) {
        if (this.balance < amount) {
            throw new IllegalArgumentException("잔액이 부족합니다.");
        }
        this.balance -= amount;
    }

    public void updateAddress(String address) {
        this.walletAddress = address;
    }

    public void updatePrivateKeyEnc(String encryptedKey) {
        this.walletPrivateKeyEnc = encryptedKey;
    }
}
