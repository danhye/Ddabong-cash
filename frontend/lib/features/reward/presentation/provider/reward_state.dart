import '../../data/model/reward_transaction_model.dart';

class RewardState {
  final RewardHistory? rewardHistory;
  final bool isLoading;
  final String? error;

  RewardState({
    this.rewardHistory,
    this.isLoading = false,
    this.error,
  });

  RewardState copyWith({
    RewardHistory? rewardHistory,
    bool? isLoading,
    String? error,
  }) {
    return RewardState(
      rewardHistory: rewardHistory ?? this.rewardHistory,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}
