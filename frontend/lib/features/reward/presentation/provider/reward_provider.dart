import 'package:flutter/material.dart';
import '../../data/repository/reward_repository.dart';
import '../../data/model/reward_transaction_model.dart';
import 'reward_state.dart';

class RewardProvider extends ChangeNotifier {
  final RewardRepository _repository = RewardRepository();
  RewardState _state = RewardState();

  RewardState get state => _state;

  Future<void> fetchRewardHistory({String? rewardType, int page = 0, int size = 20}) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final rewardHistory = await _repository.getRewardHistory(
        rewardType: rewardType,
        page: page,
        size: size,
      );
      
      if (rewardHistory != null) {
        _state = _state.copyWith(rewardHistory: rewardHistory, isLoading: false);
      } else {
        _state = _state.copyWith(isLoading: false, error: '보상 내역을 불러올 수 없습니다.');
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }
}
