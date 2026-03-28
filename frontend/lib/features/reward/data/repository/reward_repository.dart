import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/reward_transaction_model.dart';
import '../../../wallet/data/model/wallet_balance_model.dart';

class RewardRepository {
  final Dio _dio = DioProvider.dio;

  Future<RewardHistory?> getRewardHistory({String? rewardType, int page = 0, int size = 20}) async {
    try {
      final response = await _dio.get('/api/customers/me/rewards', queryParameters: {
        if (rewardType != null) 'rewardType': rewardType,
        'page': page,
        'size': size,
      });

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return RewardHistory.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<WalletBalance?> getWalletBalance() async {
    try {
      print('DEBUG: Calling GET /api/customers/me/wallet');
      final response = await _dio.get('/api/customers/me/wallet');
      print('DEBUG: Wallet Response status: ${response.statusCode}');
      print('DEBUG: Wallet Response data: ${response.data}');
      
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        final wallet = WalletBalance.fromJson(json['data']);
        print('DEBUG: Successfully parsed WalletBalance. Balance: ${wallet.balance}');
        return wallet;
      }
      print('DEBUG: Wallet fetch failed with code: ${json['code']}');
      return null;
    } catch (e) {
      print('DEBUG: Error in getWalletBalance: $e');
      return null;
    }
  }
}
