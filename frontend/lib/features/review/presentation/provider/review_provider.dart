import 'package:flutter/material.dart';
import '../../data/repository/review_repository.dart';
import 'review_state.dart';
import 'package:image_picker/image_picker.dart';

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
        orderId: response.orderId,
        remainLikeQuota: response.remainLikeQuota,
        canLike: response.canLike,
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

  Future<bool> submitReview({
    required int orderId,
    required String content,
    required int rating,
    List<String>? imageUrls,
  }) async {
    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    final images = imageUrls?.asMap().entries.map((e) => {
      'imageUrl': e.value,
      'sortOrder': e.key + 1,
    }).toList();

    final success = await _repository.createReview({
      'orderId': orderId,
      'reviewContent': content,
      'rating': rating,
      if (images != null) 'images': images,
    });

    _state = _state.copyWith(isLoading: false);
    notifyListeners();
    return success;
  }

  Future<String?> uploadFile(XFile xFile) async {
    return await _repository.uploadFile(xFile);
  }

  Future<Map<String, dynamic>> likeReview(int reviewId, int orderId) async {
    final result = await _repository.likeReview(reviewId, orderId);
    if (result['success'] == true) {
      if (_state.remainLikeQuota != null && _state.remainLikeQuota! > 0) {
        _state = _state.copyWith(remainLikeQuota: _state.remainLikeQuota! - 1);
        notifyListeners();
      }
    }
    return result;
  }

  Future<void> fetchOnchainInfo(int contractId) async {
    _state = _state.copyWith(isLoading: true, errorMessage: null);
    notifyListeners();

    final response = await _repository.getContractOnchain(contractId);
    if (response != null) {
      _state = _state.copyWith(onchainInfo: response, isLoading: false);
    } else {
      _state = _state.copyWith(isLoading: false, errorMessage: '온체인 정보를 가져오는데 실패했습니다.');
    }
    notifyListeners();
  }
}
