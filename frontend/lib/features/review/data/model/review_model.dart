class ReviewListItem {
  final int reviewId;
  final int? orderId;
  final int? storeId;
  final String storeName;
  final String reviewContent;
  final int? rating;
  final int likeCount;
  final List<String> images;
  final String? customerNickname;
  final String reviewStatus;
  final DateTime createdAt;

  ReviewListItem({
    required this.reviewId,
    this.orderId,
    this.storeId,
    required this.storeName,
    required this.reviewContent,
    this.rating,
    required this.likeCount,
    this.images = const [],
    this.customerNickname,
    required this.reviewStatus,
    required this.createdAt,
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
      images: (json['images'] as List?)?.map((e) => e.toString()).toList() ?? [],
      customerNickname: json['customerNickname'],
      reviewStatus: json['reviewStatus'] ?? 'ACTIVE',
      createdAt: parseDateTime(json['createdAt']),
    );
  }
}

class ReviewListResponse {
  final List<ReviewListItem> reviews;
  final int totalCount;
  final int page;
  final int size;

  ReviewListResponse({
    required this.reviews,
    required this.totalCount,
    required this.page,
    required this.size,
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
    );
  }
}
