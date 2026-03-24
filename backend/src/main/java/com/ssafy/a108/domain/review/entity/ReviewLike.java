package com.ssafy.a108.domain.review.entity;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.user.entity.Customer;
import jakarta.persistence.*;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@Entity
@Table(name = "review_likes",
        uniqueConstraints = {
                @UniqueConstraint(
                        name = "UQ_REVIEW_LIKES",
                        columnNames = {"review_id", "customer_id"}
                )
        })
public class ReviewLike {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "review_like_id")
    private Integer reviewLikeId;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "review_id", nullable = false)
    private Review review;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "customer_id", nullable = false)
    private Customer customer;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false)
    private Order order;

    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt;

    @Builder
    public ReviewLike(Review review, Customer customer, Order order) {
        this.review = review;
        this.customer = customer;
        this.order = order;
        this.createdAt = LocalDateTime.now();
    }
}