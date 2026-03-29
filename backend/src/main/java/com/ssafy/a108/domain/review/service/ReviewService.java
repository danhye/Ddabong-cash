package com.ssafy.a108.domain.review.service;

import com.ssafy.a108.domain.order.entity.Order;
import com.ssafy.a108.domain.order.entity.OrderStatus;
import com.ssafy.a108.domain.order.repository.OrderRepository;
import com.ssafy.a108.domain.review.dto.CreateReviewRequest;
import com.ssafy.a108.domain.review.dto.ReviewDetailResponse;
import com.ssafy.a108.domain.review.dto.ReviewListResponse;
import com.ssafy.a108.domain.review.dto.ReviewLikeStatusResponse;
import com.ssafy.a108.domain.review.dto.ReviewLikeHistoryResponse;
import com.ssafy.a108.domain.review.dto.ReviewResponse;
import com.ssafy.a108.domain.review.entity.Review;
import com.ssafy.a108.domain.review.entity.ReviewImage;
import com.ssafy.a108.domain.review.entity.ReviewStatus;
import com.ssafy.a108.domain.review.repository.ReviewImageRepository;
import com.ssafy.a108.domain.review.repository.ReviewLikeRepository;
import com.ssafy.a108.domain.review.repository.ReviewRepository;
import com.ssafy.a108.global.error.BusinessException;
import com.ssafy.a108.global.error.ErrorCode;
import lombok.extern.slf4j.Slf4j;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.PageRequest;
import org.springframework.data.domain.Sort;

import java.time.LocalDateTime;
import java.util.*;
import java.util.stream.Collectors;

@Service
@Slf4j
public class ReviewService {

        private final OrderRepository orderRepository;
        private final ReviewRepository reviewRepository;
        private final ReviewImageRepository reviewImageRepository;
        private final ReviewLikeRepository reviewLikeRepository;

        public ReviewService(OrderRepository orderRepository,
                        ReviewRepository reviewRepository,
                        ReviewImageRepository reviewImageRepository,
                        ReviewLikeRepository reviewLikeRepository) {
                this.orderRepository = orderRepository;
                this.reviewRepository = reviewRepository;
                this.reviewImageRepository = reviewImageRepository;
                this.reviewLikeRepository = reviewLikeRepository;
        }

        @Transactional
        public ReviewResponse createReview(Integer customerId, CreateReviewRequest request) {
                log.info("[ReviewService] createReview - customerId: {}, orderId: {}", customerId,
                                request.getOrderId());
                if (request.getReviewContent() == null || request.getReviewContent().isBlank()) {
                        throw new BusinessException(ErrorCode.INVALID_REQUEST);
                }
                if (request.getRating() == null || request.getRating() < 1 || request.getRating() > 5) {
                        throw new BusinessException(ErrorCode.INVALID_RATING);
                }
                if (request.getImages() != null && request.getImages().size() > 5) {
                        throw new BusinessException(ErrorCode.INVALID_REQUEST);
                }

                Order order = orderRepository.findByOrderId(request.getOrderId())
                                .orElseThrow(() -> new BusinessException(ErrorCode.ORDER_NOT_FOUND));

                if (!Objects.equals(order.getCustomer().getCustomerId(), customerId)) {
                        throw new BusinessException(ErrorCode.FORBIDDEN);
                }
                if (order.getOrderStatus() != OrderStatus.DELIVERED) {
                        throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
                }
                if (order.getDeliveredAt() == null) {
                        throw new BusinessException(ErrorCode.ORDER_NOT_DELIVERED);
                }
                if (LocalDateTime.now().isAfter(order.getDeliveredAt().plusDays(3))) {
                        throw new BusinessException(ErrorCode.REVIEW_PERIOD_EXPIRED);
                }

                log.info("[ReviewService] Creating new atomic review for orderId: {}", order.getOrderId());
                Review review = Review.builder()
                                .order(order)
                                .reviewContent(request.getReviewContent().trim())
                                .rating(request.getRating().shortValue())
                                .reviewStatus(ReviewStatus.ACTIVE)
                                .build();

                review = reviewRepository.save(review);

                List<ReviewImage> savedImages = saveImagesIfPresent(review, request.getImages());
                log.info("[ReviewService] Saved {} images for reviewId: {}", savedImages.size(), review.getReviewId());

                return ReviewResponse.builder()
                                .reviewId(review.getReviewId())
                                .orderId(order.getOrderId())
                                .storeId(order.getStore().getStoreId())
                                .storeName(order.getStore().getStoreName())
                                .reviewContent(review.getReviewContent())
                                .rating(review.getRating() == null ? null : review.getRating().intValue())
                                .reviewStatus(review.getReviewStatus() != null ? review.getReviewStatus().name()
                                                : "ACTIVE")
                                .createdAt(review.getCreatedAt())
                                .images(savedImages.stream()
                                                .map(image -> ReviewResponse.ImageResponse.builder()
                                                                .reviewImageId(image.getReviewImageId())
                                                                .imageUrl(image.getImageUrl())
                                                                .sortOrder(image.getSortOrder() == null ? null
                                                                                : image.getSortOrder().intValue())
                                                                .build())
                                                .toList())
                                .build();
        }

        private List<ReviewImage> saveImagesIfPresent(Review review,
                        List<CreateReviewRequest.ImageRequest> images) {
                if (images == null || images.isEmpty()) {
                        log.info("[ReviewService] No images to save for reviewId: {}", review.getReviewId());
                        return Collections.emptyList();
                }

                log.info("[ReviewService] Preparing to save {} images for reviewId: {}", images.size(),
                                review.getReviewId());

                for (CreateReviewRequest.ImageRequest image : images) {
                        if (image.getSortOrder() == null || image.getSortOrder() < 1) {
                                throw new BusinessException(ErrorCode.INVALID_REQUEST);
                        }
                        if (image.getImageUrl() == null || image.getImageUrl().isBlank()) {
                                throw new BusinessException(ErrorCode.INVALID_REQUEST);
                        }
                }

                List<ReviewImage> reviewImages = images.stream()
                                .map(image -> {
                                        ReviewImage reviewImage = ReviewImage.builder()
                                                        .review(review)
                                                        .imageUrl(image.getImageUrl())
                                                        .sortOrder(image.getSortOrder().shortValue())
                                                        .build();
                                        review.addImage(reviewImage);
                                        return reviewImage;
                                })
                                .toList();

                List<ReviewImage> persistedImages = reviewImageRepository.saveAll(reviewImages);
                log.info("[ReviewService] reviewImageRepository.saveAll completed. Persisted size: {}",
                                persistedImages.size());

                return persistedImages;
        }

        @Transactional(readOnly = true)
        public ReviewDetailResponse getReviewDetail(Integer customerId, Integer reviewId) {
                Review review = reviewRepository.findDetailByReviewId(reviewId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.REVIEW_NOT_FOUND));

                if (review.getReviewStatus() != null && review.getReviewStatus() == ReviewStatus.INACTIVE) {
                        throw new BusinessException(ErrorCode.REVIEW_NOT_FOUND);
                }

                List<ReviewImage> images = reviewImageRepository
                                .findByReview_ReviewIdOrderBySortOrderAsc(reviewId);
                long likeCount = reviewLikeRepository.countByReview_ReviewId(reviewId);
                boolean isLiked = reviewLikeRepository
                                .existsByReview_ReviewIdAndCustomer_CustomerId(reviewId, customerId);

                return ReviewDetailResponse.builder()
                                .reviewId(review.getReviewId())
                                .orderId(review.getOrder().getOrderId())
                                .storeId(review.getOrder().getStore().getStoreId())
                                .storeName(review.getOrder().getStore().getStoreName())
                                .customerId(review.getOrder().getCustomer().getCustomerId())
                                .customerNickname(review.getOrder().getCustomer().getNickname())
                                .reviewContent(review.getReviewContent())
                                .rating(review.getRating() == null ? null : review.getRating().intValue())
                                .images(images.stream()
                                                .map(image -> ReviewDetailResponse.ImageResponse.builder()
                                                                .reviewImageId(image.getReviewImageId())
                                                                .imageUrl(image.getImageUrl())
                                                                .sortOrder(image.getSortOrder() == null ? null
                                                                                : image.getSortOrder().intValue())
                                                                .build())
                                                .toList())
                                .likeCount((int) likeCount)
                                .isLiked(isLiked)
                                .reviewStatus(review.getReviewStatus() != null ? review.getReviewStatus().name()
                                                : "ACTIVE")
                                .createdAt(review.getCreatedAt())
                                .build();
        }

        @Transactional(readOnly = true)
        public ReviewLikeStatusResponse getReviewLikeStatus(Integer customerId, Integer reviewId) {
                Review review = reviewRepository.findDetailByReviewId(reviewId)
                                .orElseThrow(() -> new BusinessException(ErrorCode.REVIEW_NOT_FOUND));

                if (review.getReviewStatus() != null && review.getReviewStatus() == ReviewStatus.INACTIVE) {
                        throw new BusinessException(ErrorCode.REVIEW_NOT_FOUND);
                }

                long likeCount = reviewLikeRepository.countByReview_ReviewId(reviewId);
                boolean isLiked = reviewLikeRepository
                                .existsByReview_ReviewIdAndCustomer_CustomerId(reviewId, customerId);

                int totalReward = review.getOrder().getStore().getStoreRewardAmount();
                int reviewerReward = totalReward * 80 / 100;
                int likerReward = totalReward - reviewerReward;

                return ReviewLikeStatusResponse.builder()
                                .reviewId(review.getReviewId())
                                .likeCount((int) likeCount)
                                .isLiked(isLiked)
                                .likerReward(likerReward)
                                .build();
        }

        @Transactional(readOnly = true)
        public ReviewListResponse getMyReviews(Integer customerId, int page, int size) {
                PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
                Page<Review> reviewPage = reviewRepository
                                .findByOrder_Customer_CustomerIdAndReviewContentNot(customerId, "", pageRequest);

                List<Review> reviews = reviewPage.getContent();
                Map<Integer, Long> likeCountMap;
                if (reviews.isEmpty()) {
                        likeCountMap = Collections.emptyMap();
                } else {
                        List<Integer> reviewIds = reviews.stream()
                                        .map(Review::getReviewId)
                                        .toList();
                        likeCountMap = reviewLikeRepository.countByReviewIds(reviewIds).stream()
                                        .collect(Collectors.toMap(
                                                        row -> (Integer) row[0],
                                                        row -> (Long) row[1]));
                }

                Set<Integer> likedReviewIds = reviews.isEmpty() ? Collections.emptySet()
                                : new HashSet<>(reviewLikeRepository.findLikedReviewIds(
                                                reviews.stream().map(Review::getReviewId).toList(), customerId));

                List<ReviewListResponse.ReviewListItem> items = reviews.stream()
                                .map(review -> ReviewListResponse.ReviewListItem.builder()
                                                .reviewId(review.getReviewId())
                                                .orderId(review.getOrder().getOrderId())
                                                .storeName(review.getOrder().getStore().getStoreName())
                                                .reviewContent(review.getReviewContent())
                                                .rating(review.getRating() == null ? null
                                                                : review.getRating().intValue())
                                                .likeCount(likeCountMap.getOrDefault(review.getReviewId(), 0L)
                                                                .intValue())
                                                .isLiked(likedReviewIds.contains(review.getReviewId()))
                                                .images(review.getImages().stream().map(ReviewImage::getImageUrl)
                                                                .toList())
                                                .customerNickname(review.getOrder().getCustomer().getNickname())
                                                .reviewStatus(review.getReviewStatus() != null
                                                                ? review.getReviewStatus().name()
                                                                : "ACTIVE")
                                                .createdAt(review.getCreatedAt())
                                                .orderItems(review.getOrder().getOrderItems().stream()
                                                                .map(item -> ReviewListResponse.OrderItemInfo.builder()
                                                                                .menuId(item.getMenu().getMenuId())
                                                                                .menuName(item.getMenu().getMenuName())
                                                                                .price(item.getMenu().getPrice())
                                                                                .quantity(item.getQuantity() == null ? 0
                                                                                                : item.getQuantity()
                                                                                                                .intValue())
                                                                                .build())
                                                                .collect(Collectors.toList()))
                                                .build())
                                .collect(Collectors.toList());

                return ReviewListResponse.builder()
                                .reviews(items)
                                .totalCount(reviewPage.getTotalElements())
                                .page(page)
                                .size(size)
                                .build();
        }

        @Transactional(readOnly = true)
        public ReviewLikeHistoryResponse getMyLikedReviews(Integer customerId, int page, int size) {
                PageRequest pageRequest = PageRequest.of(page, size, Sort.by(Sort.Direction.DESC, "createdAt"));
                Page<ReviewLikeHistoryResponse.ReviewLikeHistoryItem> likePage = reviewLikeRepository
                                .findLikeHistoryByCustomerId(customerId, pageRequest);

                return ReviewLikeHistoryResponse.builder()
                                .reviews(likePage.getContent())
                                .totalCount(likePage.getTotalElements())
                                .page(page)
                                .size(size)
                                .build();
        }

        @Transactional(readOnly = true)
        public ReviewListResponse getStoreReviews(
                        Integer storeId, Integer customerId,
                        int page, int size) {

                PageRequest pageRequest = PageRequest.of(
                                page, size, Sort.by(Sort.Direction.DESC, "createdAt"));

                Page<Review> reviewPage = reviewRepository
                                .findByOrder_Store_StoreIdAndReviewContentIsNotNullAndReviewContentNot(
                                                storeId, "", pageRequest);

                List<Review> reviews = reviewPage.getContent();
                Map<Integer, Long> likeCountMap;
                if (reviews.isEmpty()) {
                        likeCountMap = Collections.emptyMap();
                } else {
                        List<Integer> reviewIds = reviews.stream()
                                        .map(Review::getReviewId)
                                        .toList();
                        likeCountMap = reviewLikeRepository.countByReviewIds(reviewIds).stream()
                                        .collect(Collectors.toMap(
                                                        row -> (Integer) row[0],
                                                        row -> (Long) row[1]));
                }

                Set<Integer> likedReviewIds = (customerId == null || reviews.isEmpty()) ? Collections.emptySet()
                                : new HashSet<>(reviewLikeRepository.findLikedReviewIds(
                                                reviews.stream().map(Review::getReviewId).toList(), customerId));

                List<ReviewListResponse.ReviewListItem> items = reviews.stream()
                                .map(review -> ReviewListResponse.ReviewListItem.builder()
                                                .reviewId(review.getReviewId())
                                                .orderId(review.getOrder().getOrderId())
                                                .storeId(review.getOrder().getStore().getStoreId())
                                                .storeName(review.getOrder().getStore().getStoreName())
                                                .reviewContent(review.getReviewContent())
                                                .rating(review.getRating() == null ? null
                                                                : review.getRating().intValue())
                                                .likeCount(likeCountMap.getOrDefault(review.getReviewId(), 0L)
                                                                .intValue())
                                                .isLiked(likedReviewIds.contains(review.getReviewId()))
                                                .images(review.getImages().stream().map(ReviewImage::getImageUrl)
                                                                .toList())
                                                .customerNickname(review.getOrder().getCustomer().getNickname())
                                                .reviewStatus(review.getReviewStatus() != null
                                                                ? review.getReviewStatus().name()
                                                                : "ACTIVE")
                                                .createdAt(review.getCreatedAt())
                                                .orderItems(review.getOrder().getOrderItems().stream()
                                                                .map(item -> ReviewListResponse.OrderItemInfo.builder()
                                                                                .menuId(item.getMenu().getMenuId())
                                                                                .menuName(item.getMenu().getMenuName())
                                                                                .price(item.getMenu().getPrice())
                                                                                .quantity(item.getQuantity() == null ? 0
                                                                                                : item.getQuantity()
                                                                                                                .intValue())
                                                                                .build())
                                                                .collect(Collectors.toList()))
                                                .build())
                                .collect(Collectors.toList());

                boolean canLike = false;
                LocalDateTime likeExpiredAt = null;
                Integer remainLikeQuota = 0;
                Integer orderId = null;

                if (customerId != null) {
                        LocalDateTime cutoff = LocalDateTime.now().minusDays(3);
                        Optional<Order> likeableOrder = orderRepository
                                        .findLikeableOrder(storeId, customerId, cutoff);

                        if (likeableOrder.isPresent()) {
                                Order order = likeableOrder.get();
                                likeExpiredAt = order.getDeliveredAt().plusDays(3);
                                orderId = order.getOrderId();

                                Review myReview = reviewRepository
                                                .findByOrder_OrderId(order.getOrderId())
                                                .orElse(null);

                                if (myReview != null
                                                && myReview.getReviewContent() != null
                                                && !myReview.getReviewContent().isBlank()) {

                                        long usedLikeCount = reviewLikeRepository
                                                        .countByOrder_OrderId(order.getOrderId());
                                        remainLikeQuota = (int) (order.getLikeQuota() - usedLikeCount);
                                        canLike = remainLikeQuota > 0;
                                }
                        }
                }

                return ReviewListResponse.builder()
                                .reviews(items)
                                .totalCount(reviewPage.getTotalElements())
                                .page(page)
                                .size(size)
                                .canLike(canLike)
                                .likeExpiredAt(likeExpiredAt)
                                .remainLikeQuota(remainLikeQuota)
                                .orderId(orderId)
                                .build();
        }
}