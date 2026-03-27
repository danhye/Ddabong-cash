import 'package:dio/dio.dart';
import 'package:flutter_application_1/core/network/dio_provider.dart';
import '../model/business_order_model.dart';

class BusinessOrderRepository {
  final Dio _dio = DioProvider.dio;

  Future<List<BusinessOrderSummary>> getBusinessOrders({
    int? storeId,
    String? status,
    int page = 0,
    int size = 20,
  }) async {
    try {
      final Map<String, dynamic> queryParameters = {
        'storeId': storeId,
        'page': page,
        'size': size,
      };
      if (status != null && status != 'ALL') {
        queryParameters['status'] = status;
      }

      final response = await _dio.get(
        '/api/businesses/me/orders',
        queryParameters: queryParameters,
      );

      if (response.statusCode == 200 && response.data['code'] == 'SUCCESS') {
        final List<dynamic> orders = response.data['data']['orders'];
        return orders.map((e) => BusinessOrderSummary.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  Future<bool> confirmOrder(int orderId) async {
    try {
      final response = await _dio.patch('/api/businesses/me/orders/$orderId/confirm');
      return response.statusCode == 200 && response.data['code'] == 'SUCCESS';
    } catch (e) {
      return false;
    }
  }

  Future<bool> deliverOrder(int orderId) async {
    try {
      final response = await _dio.patch('/api/businesses/me/orders/$orderId/deliver');
      return response.statusCode == 200 && response.data['code'] == 'SUCCESS';
    } catch (e) {
      return false;
    }
  }

  Future<bool> cancelOrder(int orderId, {String? reason}) async {
    try {
      final response = await _dio.patch(
        '/api/businesses/me/orders/$orderId/cancel',
        data: reason != null ? {'cancelReason': reason} : null,
      );
      return response.statusCode == 200 && response.data['code'] == 'SUCCESS';
    } catch (e) {
      return false;
    }
  }
}
