import '../../data/model/review_model.dart';

class ReviewState {
  final List<ReviewListItem> storeReviews;
  final bool isLoading;
  final String? errorMessage;
  final int totalCount;
  final int page;

  ReviewState({
    this.storeReviews = const [],
    this.isLoading = false,
    this.errorMessage,
    this.totalCount = 0,
    this.page = 0,
  });

  ReviewState copyWith({
    List<ReviewListItem>? storeReviews,
    bool? isLoading,
    String? errorMessage,
    int? totalCount,
    int? page,
  }) {
    return ReviewState(
      storeReviews: storeReviews ?? this.storeReviews,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      totalCount: totalCount ?? this.totalCount,
      page: page ?? this.page,
    );
  }
}
