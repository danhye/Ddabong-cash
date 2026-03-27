package com.ssafy.a108.domain.wallet.entity;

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

    @Column(name = "balance", nullable = false)
    private Integer balance;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id")
    private User user;

    @Column(name = "encrypted_private_key", length = 500)
    private String encryptedPrivateKey;

    @Builder
    public Wallet(WalletType walletType, String walletAddress,
                  String encryptedPrivateKey, User user) {
        this.walletType = walletType;
        this.walletAddress = walletAddress;
        this.encryptedPrivateKey = encryptedPrivateKey;
        this.balance = 0;
        this.user = user;
    }

    public void updateAddress(String walletAddress) {
        this.walletAddress = walletAddress;
    }

    public void updatePrivateKey(String encryptedPrivateKey) {
        this.encryptedPrivateKey = encryptedPrivateKey;
    }

    public void increaseBalance(int amount) {
        this.balance += amount;
    }

    public void decreaseBalance(int amount) {
        if (this.balance < amount) {
            throw new IllegalArgumentException("Insufficient balance.");
        }
        this.balance -= amount;
    }
}
