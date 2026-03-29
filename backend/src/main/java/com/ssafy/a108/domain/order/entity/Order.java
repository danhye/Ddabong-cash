package com.ssafy.a108.domain.order.entity;

import com.ssafy.a108.domain.store.entity.Store;
import com.ssafy.a108.domain.user.entity.Customer;
import com.ssafy.a108.global.common.entity.BaseEntity;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;
import java.util.ArrayList;
import java.util.List;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "orders")
public class Order extends BaseEntity {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "order_id")
    private Integer orderId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "store_id", nullable = false)
    private Store store;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @Column(name = "order_amount", nullable = false)
    private Integer orderAmount;

    @Column(name = "order_status", nullable = false, length = 20)
    @Enumerated(EnumType.STRING)
    private OrderStatus orderStatus;

    @Column(name = "review_contract_agreed", nullable = false)
    private Boolean reviewContractAgreed;

    @Column(name = "delivered_at")
    private LocalDateTime deliveredAt;

    @Column(name = "reward_pool", nullable = false)
    private Integer rewardPool;

    @Column(name = "like_quota", nullable = false)
    private Short likeQuota;

    @Builder
    public Order(Store store, Customer customer, Integer orderAmount,
            Boolean reviewContractAgreed, Integer rewardPool, Short likeQuota) {
        this.store = store;
        this.customer = customer;
        this.orderAmount = orderAmount;
        this.reviewContractAgreed = reviewContractAgreed;
        this.rewardPool = rewardPool;
        this.likeQuota = likeQuota;
        this.orderStatus = OrderStatus.CREATED;
    }

    // 주문 확정 처리
    public void confirm() {
        this.orderStatus = OrderStatus.CONFIRMED;
    }

    // 배달 완료 처리
    public void deliver() {
        this.orderStatus = OrderStatus.DELIVERED;
        this.deliveredAt = LocalDateTime.now();
    }

    // 주문 취소 처리
    public void cancel() {
        this.orderStatus = OrderStatus.CANCELLED;
    }

    // 리뷰 이벤트 동의
    public void agreeReviewContract(short likeQuota) {
        this.reviewContractAgreed = true;
        this.likeQuota = likeQuota;
    }

    @OneToMany(mappedBy = "order", fetch = FetchType.LAZY)
    private List<OrderItem> orderItems = new ArrayList<>();
}