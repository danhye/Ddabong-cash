import 'package:flutter/material.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import 'package:flutter_application_1/features/business/data/model/settlement.dart';
import 'package:dio/dio.dart';

class BusinessSettlementProvider extends ChangeNotifier {
  final Dio _dio = DioProvider.dio;
  
  List<Settlement> _settlements = [];
  bool _isLoading = false;
  String? _error;

  List<Settlement> get settlements => _settlements;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSettlementHistory() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final response = await _dio.get('/api/settlements/history');
      if (response.data['code'] == 'SUCCESS') {
        final List<dynamic> data = response.data['data'];
        _settlements = data.map((json) => Settlement.fromJson(json)).toList();
      } else {
        _error = response.data['message'] ?? '데이터를 불러오지 못했습니다.';
      }
    } catch (e) {
      _error = '정산 내역을 가져오는 중 오류가 발생했습니다.';
      print('BusinessSettlementProvider error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
}
