package com.ssafy.a108.domain.review.entity;

import com.ssafy.a108.domain.order.entity.Order;
import jakarta.persistence.*;
import lombok.AllArgsConstructor;
import lombok.AccessLevel;
import lombok.Builder;
import lombok.Getter;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;
import java.util.ArrayList;
import java.util.List;

@Getter
@NoArgsConstructor(access = AccessLevel.PROTECTED)
@AllArgsConstructor(access = AccessLevel.PACKAGE)
@Builder
@Entity
@Table(name = "reviews")
public class Review {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "review_id")
    private Integer reviewId;

    @OneToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "order_id", nullable = false, unique = true)
    private Order order;

    @Builder.Default
    @OneToMany(mappedBy = "review", cascade = CascadeType.ALL, orphanRemoval = true)
    @OrderBy("sortOrder ASC")
    private List<ReviewImage> images = new ArrayList<>();

    @Column(name = "review_content", nullable = false, columnDefinition = "TEXT")
    private String reviewContent;

    @Column(name = "rating", nullable = false)
    private Short rating;

    @Builder.Default
    @Column(name = "is_analyzed", nullable = false)
    private Boolean isAnalyzed = false;

    @Builder.Default
    @Column(name = "review_status", length = 20)
    @Enumerated(EnumType.STRING)
    private ReviewStatus reviewStatus = ReviewStatus.ACTIVE;

    @Builder.Default
    @Column(name = "created_at", nullable = false, updatable = false)
    private LocalDateTime createdAt = LocalDateTime.now();

    // 연관관계 편의 메소드
    public void addImage(ReviewImage image) {
        this.images.add(image);
    }

    // 리뷰 내용 작성
    public void writeContent(String content, Short rating) {
        this.reviewContent = content;
        this.rating = rating;
    }

    public void updateRating(Short rating) {
        this.rating = rating;
    }

    // 리뷰 분석 완료
    public void markAnalyzed() {
        this.isAnalyzed = true;
    }

    // 리뷰 비활성화
    public void deactivate() {
        this.reviewStatus = ReviewStatus.INACTIVE;
    }
}
