import 'package:flutter_application_1/core/config/env.dart';

class OrderItemInfo {
  final int menuId;
  final String menuName;
  final int price;
  final int quantity;

  OrderItemInfo({
    required this.menuId,
    required this.menuName,
    required this.price,
    required this.quantity,
  });

  factory OrderItemInfo.fromJson(Map<String, dynamic> json) {
    return OrderItemInfo(
      menuId: json['menuId'] ?? 0,
      menuName: json['menuName'] ?? '',
      price: json['price'] ?? 0,
      quantity: json['quantity'] ?? 0,
    );
  }
}

class ReviewListItem {
  final int reviewId;
  final int? orderId;
  final int? storeId;
  final String storeName;
  final String reviewContent;
  final int? rating;
  final int likeCount;
  final bool isLiked;
  final List<String> images;
  final String? customerNickname;
  final String reviewStatus;
  final DateTime createdAt;
  final List<OrderItemInfo> orderItems;  // 추가

  ReviewListItem({
    required this.reviewId,
    this.orderId,
    this.storeId,
    required this.storeName,
    required this.reviewContent,
    this.rating,
    required this.likeCount,
    this.isLiked = false,
    this.images = const [],
    this.customerNickname,
    required this.reviewStatus,
    required this.createdAt,
    this.orderItems = const [],  // 추가
  });

  factory ReviewListItem.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) return DateTime.parse(value);
      if (value is List) {
        return DateTime(
          value[0],
          value[1],
          value[2],
          value.length > 3 ? value[3] : 0,
          value.length > 4 ? value[4] : 0,
          value.length > 5 ? value[5] : 0,
        );
      }
      return DateTime.now();
    }

    return ReviewListItem(
      reviewId: json['reviewId'] ?? 0,
      orderId: json['orderId'],
      storeId: json['storeId'],
      storeName: json['storeName'] ?? '',
      reviewContent: json['reviewContent'] ?? '',
      rating: json['rating'] != null ? (json['rating'] as num).toInt() : null,
      likeCount: json['likeCount'] ?? 0,
      isLiked: json['isLiked'] ?? false,
      images: (json['images'] as List?)?.map((e) {
            final url = e.toString();
            if (url.startsWith('/uploads')) {
              return '${Env.baseUrl}$url';
            }
            return url;
          }).toList() ??
          [],
      customerNickname: json['customerNickname'],
      reviewStatus: json['reviewStatus'] ?? 'ACTIVE',
      createdAt: parseDateTime(json['createdAt']),
      orderItems: (json['orderItems'] as List?)  // 추가
              ?.map((e) => OrderItemInfo.fromJson(e))
              .toList() ??
          [],
    );
  }
}

class ReviewListResponse {
  final List<ReviewListItem> reviews;
  final int totalCount;
  final int page;
  final int size;
  final int? orderId;
  final int? remainLikeQuota;
  final bool canLike;

  ReviewListResponse({
    required this.reviews,
    required this.totalCount,
    required this.page,
    required this.size,
    this.orderId,
    this.remainLikeQuota,
    this.canLike = false,
  });

  factory ReviewListResponse.fromJson(Map<String, dynamic> json) {
    return ReviewListResponse(
      reviews: (json['reviews'] as List?)
              ?.map((e) => ReviewListItem.fromJson(e))
              .toList() ??
          [],
      totalCount: (json['totalCount'] as num?)?.toInt() ?? 0,
      page: (json['page'] as num?)?.toInt() ?? 0,
      size: (json['size'] as num?)?.toInt() ?? 0,
      orderId: (json['orderId'] as num?)?.toInt(),
      remainLikeQuota: (json['remainLikeQuota'] as num?)?.toInt(),
      canLike: json['canLike'] ?? false,
    );
  }
}

class ReviewContractOnchainResponse {
  final int contractId;
  final String txHash;
  final String contractAddress;
  final String txType;
  final DateTime recordedAt;

  ReviewContractOnchainResponse({
    required this.contractId,
    required this.txHash,
    required this.contractAddress,
    required this.txType,
    required this.recordedAt,
  });

  factory ReviewContractOnchainResponse.fromJson(Map<String, dynamic> json) {
    DateTime parseDateTime(dynamic value) {
      if (value == null) return DateTime.now();
      if (value is String) return DateTime.parse(value);
      if (value is List) {
        return DateTime(
          value[0], value[1], value[2],
          value.length > 3 ? value[3] : 0,
          value.length > 4 ? value[4] : 0,
          value.length > 5 ? value[5] : 0,
        );
      }
      return DateTime.now();
    }

    return ReviewContractOnchainResponse(
      contractId: json['contractId'] ?? 0,
      txHash: json['txHash'] ?? '',
      contractAddress: json['contractAddress'] ?? '',
      txType: json['txType'] ?? '',
      recordedAt: parseDateTime(json['recordedAt']),
    );
  }
}