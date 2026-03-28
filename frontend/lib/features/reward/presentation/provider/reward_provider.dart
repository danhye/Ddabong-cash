import 'package:flutter/material.dart';
import '../../data/repository/reward_repository.dart';
import '../../data/repository/exchange_repository.dart';
import '../../../wallet/data/repository/account_repository.dart';
import '../../data/model/reward_transaction_model.dart';
import '../../data/model/exchange_history_model.dart';
import '../../../wallet/data/model/wallet_balance_model.dart';
import '../../../wallet/data/model/account_model.dart';
import 'reward_state.dart';

class RewardProvider extends ChangeNotifier {
  final RewardRepository _repository = RewardRepository();
  final ExchangeRepository _exchangeRepository = ExchangeRepository();
  final AccountRepository _accountRepository = AccountRepository();
  RewardState _state = RewardState();

  RewardState get state => _state;

  Future<void> fetchRewardHistory({String? rewardType, int page = 0, int size = 20}) async {
    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final results = await Future.wait<dynamic>([
        _repository.getRewardHistory(rewardType: rewardType, page: page, size: size),
        _repository.getWalletBalance(),
        _accountRepository.getAccount(),
        _exchangeRepository.getMyExchanges(page: page, size: size),
      ]);
      
      final rewardHistory = results[0] as RewardHistory?;
      final walletBalance = results[1] as WalletBalance?;
      final linkedAccount = results[2] as AccountModel?;
      final exchangeHistory = results[3] as ExchangeHistoryResponse?;

      _state = _state.copyWith(
        rewardHistory: rewardHistory,
        exchangeHistory: exchangeHistory,
        walletBalance: walletBalance?.balance,
        linkedAccount: linkedAccount,
        isLoading: false,
      );

      if (rewardHistory == null && walletBalance == null && exchangeHistory == null) {
         _state = _state.copyWith(error: '데이터를 불러올 수 없습니다.');
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
    }
    notifyListeners();
  }

  Future<bool> requestExchange(int amount) async {
    if (_state.linkedAccount == null) {
      _state = _state.copyWith(error: '출금 계좌가 등록되지 않았습니다.');
      notifyListeners();
      return false;
    }

    _state = _state.copyWith(isLoading: true, error: null);
    notifyListeners();

    try {
      final result = await _exchangeRepository.requestExchange(
        amount: amount,
        accountId: _state.linkedAccount!.accountId,
      );
      
      if (result['success'] == true) {
        // Refresh balance after successful exchange
        await fetchRewardHistory();
        return true;
      } else {
        _state = _state.copyWith(
          isLoading: false, 
          error: result['message'] ?? '환전 요청에 실패했습니다.'
        );
        notifyListeners();
        return false;
      }
    } catch (e) {
      _state = _state.copyWith(isLoading: false, error: e.toString());
      notifyListeners();
      return false;
    }
  }

  void clearError() {
    _state = _state.copyWith(error: null);
    notifyListeners();
  }
}
