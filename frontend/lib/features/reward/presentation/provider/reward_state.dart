import '../../data/model/reward_transaction_model.dart';
import '../../../wallet/data/model/account_model.dart';

class RewardState {
  final RewardHistory? rewardHistory;
  final int? walletBalance;
  final AccountModel? linkedAccount;
  final bool isLoading;
  final String? error;

  RewardState({
    this.rewardHistory,
    this.walletBalance,
    this.linkedAccount,
    this.isLoading = false,
    this.error,
  });

  RewardState copyWith({
    RewardHistory? rewardHistory,
    int? walletBalance,
    AccountModel? linkedAccount,
    bool? isLoading,
    String? error,
  }) {
    return RewardState(
      rewardHistory: rewardHistory ?? this.rewardHistory,
      walletBalance: walletBalance ?? this.walletBalance,
      linkedAccount: linkedAccount ?? this.linkedAccount,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
