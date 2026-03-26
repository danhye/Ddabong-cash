import 'package:flutter/material.dart';
import '../../data/repository/review_repository.dart';
import 'review_state.dart';

class ReviewProvider extends ChangeNotifier {
  final ReviewRepository _repository = ReviewRepository();
  ReviewState _state = ReviewState();

  ReviewState get state => _state;

  Future<void> fetchStoreReviews(int storeId, {int page = 0, int size = 20}) async {
    _state = _state.copyWith(isLoading: true);
    notifyListeners();

    final response = await _repository.getStoreReviews(storeId, page: page, size: size);
    
    if (response != null) {
      _state = _state.copyWith(
        storeReviews: response.reviews,
        totalCount: response.totalCount,
        page: response.page,
        isLoading: false,
      );
    } else {
      _state = _state.copyWith(
        isLoading: false,
        errorMessage: '리뷰를 가져오는데 실패했습니다.',
      );
    }
    notifyListeners();
  }
}
