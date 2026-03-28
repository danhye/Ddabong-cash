import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import 'dart:math';
import 'dart:convert';
import 'dart:developer' as developer;
import '../model/exchange_history_model.dart';

class ExchangeRepository {
  final Dio _dio = DioProvider.dio;

  String _generateIdempotencyKey() {
    final random = Random();
    final values = List<int>.generate(16, (i) => random.nextInt(256));
    return base64UrlEncode(values);
  }

  Future<Map<String, dynamic>> requestExchange({required int amount, required int accountId}) async {
    try {
      final idempotencyKey = _generateIdempotencyKey();
      final response = await _dio.post(
        '/api/exchanges',
        options: Options(headers: {'Idempotency-Key': idempotencyKey}),
        data: {
          'exchangeAmount': amount,
          'accountId': accountId,
        },
      );

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 201 || (response.statusCode == 200 && json['code'] == 'SUCCESS')) {
        return {'success': true};
      }
      return {
        'success': false,
        'message': json['message'] ?? '환전 요청에 실패했습니다.'
      };
    } catch (e) {
      String? errorMessage;
      if (e is DioException && e.response?.data != null) {
        final data = e.response!.data;
        if (data is Map) {
          errorMessage = data['message']?.toString();
        }
      }
      return {
        'success': false,
        'message': errorMessage ?? '오류가 발생했습니다: $e'
      };
    }
  }

  Future<ExchangeHistoryResponse?> getMyExchanges({String? status, int page = 0, int size = 20}) async {
    try {
      final Map<String, dynamic> queryParams = {
        'page': page,
        'size': size,
      };
      if (status != null) {
        queryParams['status'] = status;
      }

      final response = await _dio.get(
        '/api/exchanges/me',
        queryParameters: queryParams,
      );

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (json['code'] == 'SUCCESS' && json['data'] != null) {
        return ExchangeHistoryResponse.fromJson(json['data']);
      }
      return null;
    } catch (e) {
      developer.log('Error fetching exchange history: $e');
      return null;
    }
  }
}
