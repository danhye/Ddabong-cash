import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/order_model.dart';

class OrderRepository {
  final Dio _dio = DioProvider.dio;

  Future<List<OrderInfo>> getMyOrders({int page = 0, int size = 20}) async {
    try {
      final response = await _dio.get('/api/orders/me', queryParameters: {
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
        final List<dynamic> orderList = json['data']['orders'];
        return orderList.map((e) => OrderInfo.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<Map<String, dynamic>?> getOrderDetail(int orderId) async {
    try {
      final response = await _dio.get('/api/orders/$orderId');
      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      if (response.statusCode == 200 && json['code'] == 'SUCCESS') {
        return json['data'];
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Future<bool> createOrder({
    required int storeId,
    required bool reviewContractAgreed,
    required int storeRewardAmount,
    required List<Map<String, dynamic>> orderItems,
  }) async {
    try {
      final response = await _dio.post('/api/orders', data: {
        'storeId': storeId,
        'reviewContractAgreed': reviewContractAgreed,
        'storeRewardAmount': storeRewardAmount,
        'orderItems': orderItems,
      });

      final dynamic responseData = response.data;
      Map<String, dynamic> json;
      if (responseData is String) {
        json = jsonDecode(responseData);
      } else {
        json = responseData as Map<String, dynamic>;
      }

      return response.statusCode == 201 || (response.statusCode == 200 && json['code'] == 'SUCCESS');
    } catch (e) {
      return false;
    }
  }
}
