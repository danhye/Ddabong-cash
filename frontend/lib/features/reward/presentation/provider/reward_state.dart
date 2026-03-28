import '../../data/model/reward_transaction_model.dart';
import '../../data/model/exchange_history_model.dart';
import '../../../wallet/data/model/account_model.dart';

class RewardState {
  final RewardHistory? rewardHistory;
  final ExchangeHistoryResponse? exchangeHistory;
  final int? walletBalance;
  final AccountModel? linkedAccount;
  final bool isLoading;
  final String? error;

  RewardState({
    this.rewardHistory,
    this.exchangeHistory,
    this.walletBalance,
    this.linkedAccount,
    this.isLoading = false,
    this.error,
  });

  RewardState copyWith({
    RewardHistory? rewardHistory,
    ExchangeHistoryResponse? exchangeHistory,
    int? walletBalance,
    AccountModel? linkedAccount,
    bool? isLoading,
    String? error,
  }) {
    return RewardState(
      rewardHistory: rewardHistory ?? this.rewardHistory,
      exchangeHistory: exchangeHistory ?? this.exchangeHistory,
      walletBalance: walletBalance ?? this.walletBalance,
      linkedAccount: linkedAccount ?? this.linkedAccount,
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
    );
  }
}
