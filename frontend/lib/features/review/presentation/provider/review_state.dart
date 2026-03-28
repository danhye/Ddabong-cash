import '../../data/model/review_model.dart';

class ReviewState {
  final List<ReviewListItem> storeReviews;
  final bool isLoading;
  final String? errorMessage;
  final int totalCount;
  final int page;
  final ReviewContractOnchainResponse? onchainInfo;
  final int? orderId;
  final int? remainLikeQuota;
  final bool canLike;

  ReviewState({
    this.storeReviews = const [],
    this.isLoading = false,
    this.errorMessage,
    this.totalCount = 0,
    this.page = 0,
    this.onchainInfo,
    this.orderId,
    this.remainLikeQuota,
    this.canLike = false,
  });

  ReviewState copyWith({
    List<ReviewListItem>? storeReviews,
    bool? isLoading,
    String? errorMessage,
    int? totalCount,
    int? page,
    ReviewContractOnchainResponse? onchainInfo,
    int? orderId,
    int? remainLikeQuota,
    bool? canLike,
  }) {
    return ReviewState(
      storeReviews: storeReviews ?? this.storeReviews,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
      onchainInfo: onchainInfo ?? this.onchainInfo,
      orderId: orderId ?? this.orderId,
      remainLikeQuota: remainLikeQuota ?? this.remainLikeQuota,
      canLike: canLike ?? this.canLike,
    );
  }
}
